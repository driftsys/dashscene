package dev.driftsys.dashscene.demo;

import android.util.Log;
import android.view.Surface;

public class DemoNative {
    public static final long HANDLE = 7;
    public static int starts;
    public static boolean succeeds;

    public static long nativeStart(Surface surface, String scene, int width, int height,
            String captureScene, int capturePhase, float captureSignal) {
        starts++;
        return succeeds ? HANDLE : 0;
    }

    public static void nativeResize(long handle, int width, int height) {
        Log.messages.add("native: resize " + handle + " " + width + "x" + height);
    }

    public static void nativeStop(long handle) {
        Log.messages.add("native: stop " + handle);
    }

    public static String nativeReadout() { return null; }
    public static void nativeCommand(int code) {}
    public static void nativeDrag(float x) {}
}
