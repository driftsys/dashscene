// GPU frame time, from Unity's `FrameTimingManager`.
//
// The frame-cost and thread-cost lines are CPU times, and the compositor's
// cadence cannot rank two renderers that both present at the panel rate. This
// reads the GPU's own time for a frame, which the pacer does not cap.
//
// Pushed on every `Update`, not on drawn frames only: at rest the host does not
// call `Draw`, and that state is one of the two the comparison reads. A timing
// arrives some frames after the frame it describes, so the first readings after
// an entry or renderer change can belong to what was shown before it.

using UnityEngine;

namespace Driftsys.Dashscene
{
    /// <summary>Reads Unity's GPU frame time, one reading per frame.</summary>
    public sealed class DashsceneGpuTime
    {
        /// The command-line argument that turns the instrument off.
        public const string OffArgument = "-no-gpu-time";

        /// <summary>True when this instrument is collecting.</summary>
        public bool Armed { get; }

        /// Why it is not collecting, for the log. Null while it is.
        public string Reason { get; }

        /// Reused by every push, so a push allocates nothing until a window
        /// closes.
        private readonly FrameTiming[] _timings = new FrameTiming[1];

        private readonly GpuTimeAccumulator _accumulator = new GpuTimeAccumulator();

        /// The `frameStartTimestamp` of the last timing counted. Unity documents
        /// that `GetLatestTimings` returns the last finished frame, and not that
        /// each call returns a new one, so a repeat is counted as unread.
        private ulong _lastFrameStart;

        /// <summary>Arms, unless `args` or the player's build turns it off.</summary>
        ///
        /// `args` is the host's command line, passed in as
        /// <see cref="DashsceneThreadCost"/> takes it.
        public DashsceneGpuTime(string[] args)
        {
            if (System.Array.IndexOf(args, OffArgument) >= 0)
            {
                Reason = OffArgument;
                return;
            }

            if (!FrameTimingManager.IsFeatureEnabled())
            {
                Reason = "frame timing stats are off in this player "
                    + "(PlayerSettings.enableFrameTimingStats)";
                return;
            }

            Armed = true;
        }

        /// <summary>Takes one frame, and returns a sample when a window closes.</summary>
        ///
        /// Null while the instrument is disarmed, so a host pushes
        /// unconditionally and logs what comes back. Call it once per `Update`.
        /// `entry` is the host's index of what is on screen, and `label` its name.
        public GpuTimeSample Push(int entry, string label, int width, int height)
        {
            if (!Armed)
            {
                return null;
            }

            FrameTimingManager.CaptureFrameTimings();
            var read = FrameTimingManager.GetLatestTimings(1, _timings) > 0
                && _timings[0].frameStartTimestamp != _lastFrameStart;
            if (read)
            {
                _lastFrameStart = _timings[0].frameStartTimestamp;
            }

            return _accumulator.Push(
                entry, label, width, height, read ? _timings[0].gpuFrameTime : 0.0, read);
        }

        /// <summary>Discards the open window.</summary>
        ///
        /// For a change <see cref="Push"/> is not told of, such as the renderer:
        /// a new entry or extent already discards it.
        public void Reset()
        {
            _accumulator.Reset();
        }
    }
}
