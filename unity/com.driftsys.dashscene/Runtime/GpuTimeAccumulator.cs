// The GPU-time line's sampling, kept outside `Runtime/Engine/` so
// `unity/ffi-check` executes it. The mean and the percentiles are
// `ThreadCostMath`'s, so this line and the thread-cost line use one arithmetic.

namespace Driftsys.Dashscene
{
    /// <summary>One reported window of GPU frame times.</summary>
    public sealed class GpuTimeSample
    {
        /// <summary>What was on screen: the host's own label for the entry.</summary>
        public string Entry;

        /// <summary>The width it was presented at, in pixels.</summary>
        public int Width;

        /// <summary>The height it was presented at, in pixels.</summary>
        public int Height;

        /// <summary>How many frames of the window carried a reading above zero.</summary>
        public int Frames;

        /// <summary>How many frames of the window had a zero, negative, absent or repeated reading.</summary>
        public int Unread;

        /// <summary>The mean GPU frame time, in milliseconds.</summary>
        ///
        /// Null where <see cref="Frames"/> is 0, as the three below are: a zero
        /// would read as a GPU that did no work.
        public double? Mean;

        /// <summary>The median GPU frame time, in milliseconds.</summary>
        public double? P50;

        /// <summary>The 95th percentile GPU frame time, in milliseconds.</summary>
        public double? P95;

        /// <summary>The slowest GPU frame time, in milliseconds.</summary>
        public double? Max;

        /// <summary>The line, without the prefix the host logs it under.</summary>
        ///
        /// An em dash stands for each statistic of a window with no reading.
        public string Line()
        {
            return string.Format(
                System.Globalization.CultureInfo.InvariantCulture,
                "{0} at {1}x{2} over {3} frames — "
                + "gpu mean {4} p50 {5} p95 {6} max {7} ms, unread {8}",
                Entry, Width, Height, Frames,
                ThreadCostSample.Milliseconds(Mean), ThreadCostSample.Milliseconds(P50),
                ThreadCostSample.Milliseconds(P95), ThreadCostSample.Milliseconds(Max),
                Unread);
        }
    }

    /// <summary>Collects GPU frame times until a full window is in hand.</summary>
    ///
    /// A push whose entry, width or height differs from the open window's
    /// discards that window and is the first frame of a new one. A host calls
    /// <see cref="Reset"/> for a change those three do not show, such as the
    /// renderer.
    public sealed class GpuTimeAccumulator
    {
        /// <summary>How many frames one window covers, read and unread together.</summary>
        public const int Sample = 240;

        private readonly double[] _gpu = new double[Sample];

        /// How many frames of the open window carried a reading.
        private int _read;

        /// How many frames of the open window did not.
        private int _unread;

        /// The entry and extent of the open window, compared field by field so
        /// that a push composes no string. The entry is its index, because two
        /// entries can carry one label.
        private int _entry;
        private int _width;
        private int _height;

        /// <summary>Takes one frame, and returns a sample when the window closes.</summary>
        ///
        /// `entry` is the host's index of what is on screen, and `label` is the
        /// name the sample carries. `read` is false where no new timing was
        /// available for the frame. That frame and one whose `gpuMs` is zero or
        /// less count as unread and stay out of the statistics.
        public GpuTimeSample Push(
            int entry, string label, int width, int height, double gpuMs, bool read)
        {
            if (entry != _entry || width != _width || height != _height)
            {
                Reset();
                _entry = entry;
                _width = width;
                _height = height;
            }

            if (!read || gpuMs <= 0)
            {
                _unread++;
            }
            else
            {
                _gpu[_read] = gpuMs;
                _read++;
            }

            if (_read + _unread < Sample)
            {
                return null;
            }

            var sample = new GpuTimeSample
            {
                Entry = label,
                Width = width,
                Height = height,
                Frames = _read,
                Unread = _unread,
            };

            if (_read > 0)
            {
                // `ThreadCostMath` reads a whole array, and the buffer's tail
                // holds values of an earlier window when a frame was unread.
                var values = new double[_read];
                System.Array.Copy(_gpu, values, _read);
                sample.Mean = ThreadCostMath.Mean(values);
                sample.P50 = ThreadCostMath.P50(values);
                sample.P95 = ThreadCostMath.P95(values);
                sample.Max = ThreadCostMath.Max(values);
            }

            Reset();
            return sample;
        }

        /// <summary>Discards the open window.</summary>
        public void Reset()
        {
            _read = 0;
            _unread = 0;
        }
    }
}
