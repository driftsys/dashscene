package android.view;
import android.app.Activity;
public class SurfaceView extends View {
    public SurfaceView(Activity activity) {}
    public SurfaceHolder getHolder() { return new Holder(); }

    public static class Holder implements SurfaceHolder {
        private final Surface surface = new Surface();
        public Surface getSurface() { return surface; }
        public void addCallback(Callback callback) {}
    }
}
