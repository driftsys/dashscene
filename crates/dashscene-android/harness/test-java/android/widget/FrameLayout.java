package android.widget;
import android.app.Activity;
import android.view.View;
import android.view.ViewGroup;
public class FrameLayout extends ViewGroup {
    public FrameLayout(Activity activity) {}
    public void addView(View view) {}
    public void addView(View view, LayoutParams params) {}
    public static class LayoutParams extends ViewGroup.LayoutParams {
        public int gravity;
        public LayoutParams(int width, int height) { super(width, height); }
    }
}
