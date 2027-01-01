package android.view;
public class View {
    public static final int VISIBLE = 0;
    public static final int GONE = 8;
    public int getWidth() { return 0; }
    public int getHeight() { return 0; }
    public void getLocationOnScreen(int[] location) {}
    public void setLayoutParams(ViewGroup.LayoutParams params) {}
    public void setOnApplyWindowInsetsListener(OnApplyWindowInsetsListener listener) {}
    public void setOnTouchListener(OnTouchListener listener) {}
    public void setFocusableInTouchMode(boolean focusable) {}
    public void requestFocus() {}

    public interface OnApplyWindowInsetsListener {
        WindowInsets onApplyWindowInsets(View view, WindowInsets insets);
    }
    public interface OnTouchListener {
        boolean onTouch(View view, MotionEvent event);
    }
}
