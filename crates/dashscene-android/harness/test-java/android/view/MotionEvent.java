package android.view;
public class MotionEvent {
    public static final int ACTION_DOWN = 0;
    public static final int ACTION_MOVE = 2;
    public static final int ACTION_CANCEL = 3;
    public static final int ACTION_POINTER_DOWN = 5;
    public int getActionMasked() { return 0; }
    public int getPointerCount() { return 1; }
    public float getX() { return 0; }
    public float getY() { return 0; }
    public static MotionEvent obtain(MotionEvent event) { return new MotionEvent(); }
    public void setAction(int action) {}
    public void recycle() {}
}
