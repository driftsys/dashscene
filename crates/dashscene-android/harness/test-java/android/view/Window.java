package android.view;
public class Window {
    public void setDecorFitsSystemWindows(boolean fits) {}
    public WindowManager.LayoutParams getAttributes() { return new WindowManager.LayoutParams(); }
    public void setAttributes(WindowManager.LayoutParams params) {}
    public WindowInsetsController getInsetsController() { return null; }
}
