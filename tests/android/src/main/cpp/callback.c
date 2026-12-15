#include <jni.h>

// The game normally receives these callbacks in NativePlatformAndroid.cpp.
JNIEXPORT void JNICALL Java_com_jaspergameengine_bridge_JasperNative_nativeComplete(
    JNIEnv *env, jclass cls, jlong id, jstring json, jstring code, jstring message) {
    jclass test = (*env)->FindClass(env, "dev/jasper/rcsmoke/Smoke");
    jmethodID result = (*env)->GetStaticMethodID(env, test, "result", "(JLjava/lang/String;Ljava/lang/String;)V");
    (*env)->CallStaticVoidMethod(env, test, result, id, json, code);
}

JNIEXPORT void JNICALL Java_com_jaspergameengine_bridge_JasperNative_nativeEmit(
    JNIEnv *env, jclass cls, jstring plugin, jstring event, jstring json) {
    jclass test = (*env)->FindClass(env, "dev/jasper/rcsmoke/Smoke");
    jmethodID received = (*env)->GetStaticMethodID(env, test, "received", "(Ljava/lang/String;Ljava/lang/String;)V");
    (*env)->CallStaticVoidMethod(env, test, received, event, json);
}
