package android.view;
public class ViewGroup extends View {
    public int getChildCount() { return 0; }
    public View getChildAt(int index) { return null; }
    public static class LayoutParams {
        public static final int MATCH_PARENT = -1;
        public static final int WRAP_CONTENT = -2;
        public LayoutParams(int width, int height) {}
    }
}
