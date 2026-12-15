package dev.jasper.rcsmoke;

import android.app.Activity;
import android.content.pm.ApplicationInfo;
import com.jaspergameengine.bridge.JasperNative;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLStreamHandler;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONObject;

// Test target only. The installer does not include this class.
public final class JasperRCFixture {
    private static volatile boolean attributed;
    private static Map<String, String> responses;

    public static boolean attributed() { return attributed; }

    public static boolean install(Map<String, String> fixtures) {
        Activity activity = JasperNative.getActivity();
        if (activity == null) return false;
        String id = activity.getPackageName();
        boolean debug = (activity.getApplicationInfo().flags & ApplicationInfo.FLAG_DEBUGGABLE) != 0;
        if (!"dev.jasper.rcsmoke".equals(id) && !("dev.jasper.rcgame".equals(id) && debug)) return false;
        if (responses != null) return true;
        responses = fixtures;
        URL.setURLStreamHandlerFactory(protocol -> {
            if (!"https".equals(protocol) && !"http".equals(protocol)) return null;
            return new URLStreamHandler() {
                @Override protected HttpURLConnection openConnection(URL url) { return new LocalResponse(url); }
            };
        });
        return true;
    }

    private static byte[] fixture(String name) {
        return responses.get(name).getBytes(StandardCharsets.UTF_8);
    }

    // Only installed in isolated fixture applications. No URLs, headers, receipts or bodies are logged.
    private static final class LocalResponse extends HttpURLConnection {
        private final ByteArrayOutputStream body = new ByteArrayOutputStream();
        LocalResponse(URL url) { super(url); }
        @Override public boolean usingProxy() { return false; }
        @Override public void connect() { }
        @Override public void disconnect() { }
        @Override public int getResponseCode() { return 200; }
        @Override public OutputStream getOutputStream() { return body; }
        @Override public InputStream getInputStream() throws IOException {
            String path = url.getPath();
            if (path.endsWith("/config/app") && responses.containsKey("config")) {
                return new ByteArrayInputStream(android.util.Base64.decode(responses.get("config"), android.util.Base64.DEFAULT));
            }
            if (path.endsWith("/receipts")) {
                try {
                    JSONObject request = new JSONObject(body.toString("UTF-8"));
                    JSONObject rule = request.optJSONObject("applied_targeting_rule");
                    if ("store".equals(request.optString("presented_offering_identifier")) &&
                            "reward-shop".equals(request.optString("presented_placement_identifier")) &&
                            rule != null && rule.optInt("revision") == 42 &&
                            "fixture-rule".equals(rule.optString("rule_id"))) attributed = true;
                } catch (org.json.JSONException ignored) { }
            }
            if (path.endsWith("/products")) {
                try {
                    java.util.List<String> ids = android.net.Uri.parse(url.toString()).getQueryParameters("id");
                    JSONObject products = new JSONObject(new String(fixture("products"), "UTF-8"));
                    JSONArray all = products.getJSONArray("product_details");
                    JSONArray filtered = new JSONArray();
                    for (int i = 0; i < all.length(); i++) {
                        JSONObject product = all.getJSONObject(i);
                        if (ids.contains(product.getString("identifier"))) filtered.put(product);
                    }
                    products.put("product_details", filtered);
                    return new ByteArrayInputStream(products.toString().getBytes("UTF-8"));
                } catch (org.json.JSONException e) { throw new IOException("Invalid test products"); }
            }
            String file = path.contains("/reward_verifications/") ? "reward" :
                    path.endsWith("/virtual_currencies") ? "currencies" :
                    path.endsWith("/offerings") ? "offerings" : "customer";
            return new ByteArrayInputStream(fixture(file));
        }
    }
}
