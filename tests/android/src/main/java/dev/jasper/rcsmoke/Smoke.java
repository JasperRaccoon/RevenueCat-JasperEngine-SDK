package dev.jasper.rcsmoke;

import android.os.Bundle;
import android.util.Log;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;
import com.jaspergameengine.bridge.JasperNative;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import org.json.JSONArray;
import org.json.JSONObject;
import org.json.JSONTokener;

public final class Smoke extends AppCompatActivity {
    private static final String TAG = "JasperRCFixture";
    private static final String PLUGIN = "JasperRevenueCat";
    private static Smoke test;
    private static int resumeAt = -1;
    private static boolean recreated;
    private boolean release;
    private JSONArray cases;
    private TextView status;
    private int index;
    private static volatile boolean updated;
    private static volatile boolean dismissed;
    private static volatile boolean simulatedError;
    private static volatile String eventKey;
    private static volatile long abandonedId;
    private static volatile boolean receivedAfterCancel;
    private static volatile boolean paywallCredit;
    private static volatile boolean centerDismissed;
    private static volatile String pendingId;
    private static volatile boolean awaitingCancellation, cancellationReceived;
    private static int taps;
    private static volatile String customPurchase, customRestore;
    private static volatile boolean expired;
    private static volatile int deniedCount;
    public static void denied(boolean denied) {
        if (denied) deniedCount++;
        else test.fail("approval unexpectedly allowed");
    }
    public static void received(String event, String json) {
        try {
            if ("customerInfoUpdated".equals(event) && new JSONObject(json).getJSONObject("entitlements")
                    .getJSONObject("active").getJSONObject("pro").getBoolean("isActive")) updated = true;
            if ("viewDismissed".equals(event)) dismissed = true;
            if ("customerCenterDismissed".equals(event)) centerDismissed = true;
            if ("paywallPurchaseCompleted".equals(event)) {
                JSONObject tx = new JSONObject(json).getJSONObject("transaction");
                paywallCredit = !tx.has("purchaseToken") && !tx.has("signature") && !tx.has("originalJson") &&
                    tx.getString("deduplicationKey").startsWith("android:token:") &&
                    tx.getString("productIdentifier").equals("gold");
            }
            if ("paywallPurchaseInitiated".equals(event)) pendingId = new JSONObject(json).getString("requestId");
            if ("paywallPurchaseCancelled".equals(event) && awaitingCancellation) {
                cancellationReceived = true;
                awaitingCancellation = false;
            }
            if ("paywallPurchaseRequested".equals(event)) {
                JSONObject request = new JSONObject(json);
                if (request.has("packageBeingPurchased")) customPurchase = request.getString("requestId");
            }
            if ("paywallRestoreRequested".equals(event)) customRestore = new JSONObject(json).getString("requestId");
            if ("paywallApprovalExpired".equals(event)) expired = true;
            if ("purchasesError".equals(event) && new JSONObject(json).getInt("nativeCode") == 42) simulatedError = true;
            if ("purchaseCompleted".equals(event)) {
                JSONObject tx = new JSONObject(json).getJSONObject("transaction");
                if (!tx.has("purchaseToken") && !tx.has("signature") && !tx.has("originalJson"))
                    eventKey = tx.getString("deduplicationKey");
                if (abandonedId != 0 && new JSONObject(json).getLong("callId") == abandonedId) {
                    if (receivedAfterCancel || !tx.getString("productIdentifier").equals("gold") ||
                        !tx.getString("deduplicationKey").startsWith("android:token:")) {
                        test.fail("cancelled owner event");
                        return;
                    }
                    receivedAfterCancel = true;
                    test.runOnUiThread(() -> {
                        test.index++;
                        test.status.postDelayed(test::next, 500);
                    });
                }
            }
        } catch (Exception e) { test.fail("event"); }
    }
    private boolean started;
    static { System.loadLibrary("rcsmoke"); }

    private byte[] fixture(String name) throws IOException {
        try (InputStream stream = getAssets().open(name.equals("config") ? "remote-config.txt" : name + ".json")) {
            ByteArrayOutputStream bytes = new ByteArrayOutputStream();
            byte[] data = new byte[4096];
            int count;
            while ((count = stream.read(data)) != -1) bytes.write(data, 0, count);
            return bytes.toByteArray();
        }
    }

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        test = this;
        JasperNative.dispatchInit(this, state);
        status = new TextView(this);
        setContentView(status);
        try {
            Approval.checkTransactions();
            java.util.Map<String, String> responses = new java.util.HashMap<>();
            for (String file : new String[]{"customer", "offerings", "products", "currencies", "reward", "config"})
                responses.put(file, new String(fixture(file), java.nio.charset.StandardCharsets.UTF_8));
            check(JasperRCFixture.install(responses), "offline transport");
            release = (getApplicationInfo().flags & android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) == 0;
            cases = new JSONArray(new String(fixture(release ? "release" : "cases"), java.nio.charset.StandardCharsets.UTF_8));
            if (!release) {
                JSONArray extras = new JSONArray(new String(fixture("android"), java.nio.charset.StandardCharsets.UTF_8));
                for (int i = 0; i < extras.length(); i++) cases.put(extras.get(i));
            }
            check(JasperNative.has(PLUGIN, "dispatch"), "registry");
            check("\"android\"".equals(JasperNative.call(PLUGIN, "platform", "[]")[0]), "platform");
            check(JasperNative.getActivity() == this, "current activity");
            check(Boolean.toString(resumeAt >= 0).equals(JasperNative.call(PLUGIN, "isConfigured", "[]")[0]), "isConfigured");
            if (resumeAt >= 0) {
                index = resumeAt;
                resumeAt = -1;
                recreated = true;
            }
        } catch (Exception e) { fail(e.getClass().getSimpleName()); }
    }

    @Override public void onStart() { super.onStart(); JasperNative.dispatchStart(); }
    @Override public void onResume() { super.onResume(); JasperNative.dispatchResume(); }
    @Override public void onPause() { JasperNative.dispatchPause(); super.onPause(); }
    @Override public void onStop() { JasperNative.dispatchStop(); super.onStop(); }
    @Override public void onDestroy() { JasperNative.dispatchDestroy(this); super.onDestroy(); }

    @Override public void onPostResume() {
        super.onPostResume();
        if (!started && !"FAIL".contentEquals(status.getText())) {
            started = true;
            status.postDelayed(this::next, 300);
        }
    }

    private void next() {
        if (awaitingCancellation) {
            status.postDelayed(this::next, 100);
            return;
        }
        if (index == cases.length()) {
            if (release) { Log.i(TAG, "PASS " + index); return; }
            check(recreated, "activity recreation");
            check(receivedAfterCancel, "cancelled owner event");
            check(updated && dismissed, "events");
            check(paywallCredit && centerDismissed, "modal events");
            check(JasperRCFixture.attributed(), "placement on receipt");
            check(simulatedError, "purchase error event");
            check(deniedCount == 2 && expired, "approval rejected then timed out");
            check(taps == 2 && cancellationReceived, "paywall gate taps and cancellation");
            status.setText("PASS");
            Log.i(TAG, "PASS " + index);
            return;
        }
        try {
            JSONArray step = cases.getJSONArray(index);
            String method = step.getString(0);
            JSONObject params = step.getJSONObject(1);
            if (params.optBoolean("interceptPurchaseInitiation")) pendingId = null;
            if ("@tap".equals(params.optString("requestId"))) {
                if (pendingId == null) {
                    status.postDelayed(this::next, 100);
                    return;
                }
                params.put("requestId", pendingId);
                taps++;
                awaitingCancellation = params.getBoolean("proceed");
            }
            if ("@pending".equals(params.optString("requestId"))) params.put("requestId", pendingId);
            String wanted = params.optString("requestId");
            if ("@purchase".equals(wanted) || "@restore".equals(wanted)) {
                String actual = "@purchase".equals(wanted) ? customPurchase : customRestore;
                if (actual == null) {
                    status.postDelayed(this::next, 100);
                    return;
                }
                params.put("requestId", actual);
            }
            params.put("_bridgeVersion", "1.0.0");
            status.setText(method);
            boolean cancel = "cancelOwner".equals(step.optString(5));
            String marker = index + " " + method + " " + step.optString(4, "");
            if (!cancel) Log.i(TAG, marker);
            JasperNative.callAsync(index + 1, PLUGIN, "dispatch", new JSONArray().put(method).put(params).toString(), false);
            if (cancel) {
                // Signal the UI driver only after removing the original callback.
                status.postDelayed(() -> {
                    abandonedId = index + 1;
                    JasperNative.cancel(abandonedId);
                    Log.i(TAG, marker);
                }, 800);
            }
        } catch (Exception e) { fail(e.getClass().getSimpleName()); }
    }

    public static void result(long id, String json, String error) {
        test.runOnUiThread(() -> test.verify(id, json, error));
    }

    private void verify(long id, String json, String error) {
        try {
            check(id == index + 1, "callback once and in order");
            check(id != abandonedId, "cancelled callback");
            JSONArray step = cases.getJSONArray(index);
            String expectedError = step.isNull(3) ? null : step.getString(3);
            check(java.util.Objects.equals(error, expectedError), "code " + error);
            if (error == null) {
                Object result = new JSONTokener(json).nextValue();
                if ("purchasePackage".equals(step.getString(0))) {
                    JSONObject tx = ((JSONObject)result).getJSONObject("transaction");
                    check(eventKey != null && eventKey.startsWith("android:token:") &&
                          eventKey.equals(tx.getString("deduplicationKey")) && !tx.has("purchaseToken"), "event id");
                }
                JSONObject expected = step.getJSONObject(2);
                for (java.util.Iterator<String> it = expected.keys(); it.hasNext();) {
                    String path = it.next();
                    Object value = result;
                    for (String part : path.split("\\.")) {
                        if ("@".equals(part)) continue;
                        value = value instanceof JSONArray ? ((JSONArray)value).get(Integer.parseInt(part))
                                : ((JSONObject)value).get(part);
                    }
                    Object want = expected.get(path);
                    boolean matches = "!string".equals(want) ? value instanceof String && !((String)value).isEmpty()
                        : want instanceof Number && value instanceof Number
                            ? ((Number)want).doubleValue() == ((Number)value).doubleValue() : want.equals(value);
                    check(matches, path);
                }
            }
            index++;
            JSONObject options = step.getJSONObject(1);
            if (!release && error == null && "configure".equals(step.getString(0))) {
                resumeAt = index;
                recreate();
            } else if (options.optBoolean("interceptPurchaseInitiation") && step.length() <= 4) {
                Approval.request();
                status.postDelayed(this::next, options.getInt("approvalTimeout") == 1 ? 1800 : 650);
            } else status.postDelayed(this::next, step.optString(4, "").equals("Custom restore") ? 650 : 180);
        } catch (Exception e) { fail(e.getClass().getSimpleName()); }
    }

    private void check(boolean ok, String field) {
        if (!ok) {
            fail(field);
            throw new IllegalStateException();
        }
    }
    private void fail(String field) {
        if ("FAIL".contentEquals(status.getText())) return;
        status.setText("FAIL");
        Log.e(TAG, "FAIL " + index + " " + field);
    }
}
