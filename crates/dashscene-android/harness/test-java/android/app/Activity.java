package android.app;

import android.content.Intent;
import android.content.res.AssetManager;
import android.content.res.Resources;
import android.os.Bundle;
import android.view.*;

public class Activity {
    /** Where the activity writes; a directory that does not exist refuses. */
    public static String filesDir = java.lang.System.getProperty("test.files");

    protected void onCreate(Bundle state) {}
    protected void onDestroy() {}
    public void launch() { onCreate(new Bundle()); }
    public void setContentView(View view) {}
    public View findViewById(int id) { return null; }
    public AssetManager getAssets() { return new AssetManager(); }
    public java.io.File getFilesDir() {
        return new java.io.File(filesDir);
    }
    public Intent getIntent() { return null; }
    public Window getWindow() { return new Window(); }
    public Resources getResources() { return new Resources(); }
    public void onWindowFocusChanged(boolean focused) {}
    public void setRequestedOrientation(int orientation) {}
    public boolean onTouchEvent(MotionEvent event) { return false; }
    public boolean onKeyDown(int code, KeyEvent event) { return false; }
}
