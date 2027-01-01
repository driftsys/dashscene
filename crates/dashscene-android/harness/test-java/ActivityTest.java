import android.app.Activity;
import android.content.res.AssetManager;
import android.util.Log;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import dev.driftsys.dashscene.DashsceneNative;
import dev.driftsys.dashscene.HarnessActivity;
import dev.driftsys.dashscene.demo.DemoActivity;
import dev.driftsys.dashscene.demo.DemoNative;
import java.util.ArrayList;
import java.util.List;

public final class ActivityTest {
    private static final String WAIT = "no drawable extent was ever reported, so nothing was started";
    private static final String FAILED = "no runtime handle, nothing to hand back";
    private static final int[] DRAWABLE = {1080, 1920};
    private static final int[] EMPTY = {0, 0};
    private static int cases;
    private static int failures;
    /** The harness can call no entry point, so no extent is expected to start one. */
    private static boolean unstartable;

    private final boolean harness;
    private final String prefix;
    private final String complete;
    private final SurfaceHolder.Callback callbacks;
    private final List<String> errors = new ArrayList<>();

    private ActivityTest(boolean harness) {
        this.harness = harness;
        prefix = "dashscene: " + (harness ? "harness" : "demo") + ": surfaceDestroyed — ";
        complete = harness ? "handshake complete, returning" : "handshake complete";
        Activity activity = harness ? new HarnessActivity() : new DemoActivity();
        activity.launch();
        callbacks = (SurfaceHolder.Callback) activity;
    }

    private int starts() {
        return harness ? DashsceneNative.starts : DemoNative.starts;
    }

    private void check(boolean condition, String message) {
        if (!condition) {
            errors.add(message);
        }
    }

    // Drive one surface through its extents. Check each start count as it occurs,
    // then the order of the resizes, the hand-back and the exit marker.
    private void surface(boolean succeeds, String expected, int[]... extents) {
        DashsceneNative.succeeds = succeeds;
        DemoNative.succeeds = succeeds;
        Log.messages.clear();
        SurfaceHolder holder = new SurfaceView.Holder();
        int expectedStarts = starts();
        boolean running = false;
        List<String> expectedEvents = new ArrayList<>();
        callbacks.surfaceCreated(holder);
        check(starts() == expectedStarts, "unexpected start in surfaceCreated");
        for (int[] extent : extents) {
            if (running) {
                expectedEvents.add("native: resize " + DashsceneNative.HANDLE + " " + extent[0] + "x" + extent[1]);
            } else if (extent[0] > 0 && extent[1] > 0 && !unstartable) {
                expectedStarts += harness && !succeeds ? 2 : 1;
                running = succeeds;
            }
            callbacks.surfaceChanged(holder, 0, extent[0], extent[1]);
            check(starts() == expectedStarts,
                    "after " + extent[0] + "x" + extent[1] + ": expected " + expectedStarts + " starts, got " + starts());
        }
        callbacks.surfaceDestroyed(holder);
        check(starts() == expectedStarts, "unexpected start in surfaceDestroyed");
        if (running) {
            expectedEvents.add("native: stop " + DashsceneNative.HANDLE);
        }
        expectedEvents.add(prefix + expected);

        List<String> events = Log.messages.stream()
                .filter(message -> message.startsWith("native: ")
                        || message.equals(prefix + WAIT)
                        || message.equals(prefix + FAILED)
                        || message.equals(prefix + complete))
                .toList();
        check(events.equals(expectedEvents), "expected " + expectedEvents + ", got " + events);
        check(!Log.messages.isEmpty()
                        && Log.messages.get(Log.messages.size() - 1).equals(prefix + expected),
                "final marker did not match");
    }

    private void report(String name) {
        cases++;
        if (errors.isEmpty()) {
            System.out.println("  ok   " + name);
        } else {
            failures++;
            System.out.println("  FAIL " + name + " — " + String.join("; ", errors));
        }
    }

    private static void run(boolean harness) {
        String name = harness ? "harness" : "demo";
        ActivityTest test = new ActivityTest(harness);
        test.surface(false, WAIT, EMPTY);
        test.report(name + " a: zero extent");

        test = new ActivityTest(harness);
        test.surface(false, FAILED, DRAWABLE);
        test.report(name + " b: failed start");

        test = new ActivityTest(harness);
        test.surface(false, FAILED, DRAWABLE, EMPTY);
        test.report(name + " c: failed start then zero extent");

        test = new ActivityTest(harness);
        test.surface(true, test.complete, DRAWABLE);
        test.report(name + " d: successful start");

        test = new ActivityTest(harness);
        test.surface(true, test.complete, DRAWABLE);
        test.surface(false, WAIT, EMPTY);
        test.report(name + " e: successful start then zero-only surface");

        test = new ActivityTest(harness);
        test.surface(false, FAILED, DRAWABLE);
        test.surface(false, WAIT, EMPTY);
        test.report(name + " f: failed start then zero-only surface");

        test = new ActivityTest(harness);
        test.surface(true, test.complete, EMPTY, DRAWABLE);
        test.report(name + " g: zero extent then successful start");

        test = new ActivityTest(harness);
        test.surface(false, FAILED, EMPTY, DRAWABLE);
        test.report(name + " h: zero extent then failed start");

        test = new ActivityTest(harness);
        test.surface(true, WAIT, new int[] {1080, 0});
        test.report(name + " i: no height");

        test = new ActivityTest(harness);
        test.surface(true, WAIT, new int[] {0, 1920});
        test.report(name + " j: no width");

        test = new ActivityTest(harness);
        test.surface(true, test.complete, DRAWABLE, new int[] {1920, 1080});
        test.report(name + " k: successful start then second extent");

        test = new ActivityTest(harness);
        test.surface(false, WAIT, EMPTY);
        test.surface(false, FAILED);
        test.report(name + " l: a wait does not carry over to the next surface");
    }

    private static void runUnstartable() {
        String writable = Activity.filesDir;
        unstartable = true;
        AssetManager.hasCascade = false;
        Activity.filesDir = writable + "/absent";
        ActivityTest test = new ActivityTest(true);
        test.surface(false, FAILED, DRAWABLE, EMPTY);
        test.report("harness m: no entry point to call, then zero extent");
        AssetManager.hasCascade = true;
        Activity.filesDir = writable;

        AssetManager.hasDocument = false;
        test = new ActivityTest(true);
        test.surface(true, FAILED, DRAWABLE);
        test.report("harness n: unreadable document");
        AssetManager.hasDocument = true;
        unstartable = false;
    }

    public static void main(String[] args) {
        run(true);
        run(false);
        runUnstartable();
        System.out.println("activity-test: " + cases + " cases, " + failures + " failed");
        if (cases != 26 || failures != 0) {
            System.exit(1);
        }
    }
}
