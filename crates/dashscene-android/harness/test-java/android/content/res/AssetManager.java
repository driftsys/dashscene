package android.content.res;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;

public class AssetManager {
    /** False makes the cascade unreadable. */
    public static boolean hasCascade = true;
    /** False makes every other asset unreadable, the document among them. */
    public static boolean hasDocument = true;

    public InputStream open(String name) throws IOException {
        if (name.equals("cascade") ? !hasCascade : !hasDocument) {
            throw new IOException(name);
        }
        // Supply a document and a complete cascade to exercise both start paths.
        return new ByteArrayInputStream(
                (name.equals("cascade") ? "Test\t400" : "test").getBytes(StandardCharsets.UTF_8));
    }
}
