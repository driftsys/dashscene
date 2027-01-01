package dev.driftsys.dashscene;

import android.util.Log;
import android.view.Surface;

public class DashsceneNative {
    public static final long HANDLE = 7;
    public static int starts;
    public static boolean succeeds;
    public static int nativeAbiVersion() { return 1; }

    public static long nativeSurfaceCreatedMapped(
            Surface surface, String path, int root, DsFace[] faces, int width, int height) {
        starts++;
        return succeeds ? HANDLE : 0;
    }

    public static long nativeSurfaceCreatedWithText(
            Surface surface, byte[] document, DsFace[] faces, int width, int height) {
        starts++;
        return succeeds ? HANDLE : 0;
    }

    public static void nativeSurfaceChanged(long handle, int width, int height) {
        Log.messages.add("native: resize " + handle + " " + width + "x" + height);
    }

    public static void nativeSurfaceDestroyed(long handle) {
        Log.messages.add("native: stop " + handle);
    }
}
