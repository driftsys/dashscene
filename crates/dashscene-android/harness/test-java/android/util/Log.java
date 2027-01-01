package android.util;

import java.util.ArrayList;
import java.util.List;

public class Log {
    public static final List<String> messages = new ArrayList<>();
    public static void i(String tag, String message) { messages.add(tag + ": " + message); }
    public static void w(String tag, String message) { i(tag, message); }
    public static void e(String tag, String message) { i(tag, message); }
    public static void e(String tag, String message, Throwable error) { i(tag, message); }
}
