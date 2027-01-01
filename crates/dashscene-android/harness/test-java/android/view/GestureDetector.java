package android.view;
import android.app.Activity;
public class GestureDetector {
    public GestureDetector(Activity activity, SimpleOnGestureListener listener) {}
    public boolean onTouchEvent(MotionEvent event) { return false; }
    public static class SimpleOnGestureListener {
        public boolean onDown(MotionEvent event) { return false; }
        public boolean onSingleTapUp(MotionEvent event) { return false; }
        public void onLongPress(MotionEvent event) {}
        public boolean onFling(MotionEvent down, MotionEvent up, float vx, float vy) { return false; }
    }
}
