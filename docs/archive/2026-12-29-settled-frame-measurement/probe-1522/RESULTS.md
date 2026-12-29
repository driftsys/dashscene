# Host interval probe 1522

Base 0525198aeb789995dfe4865dbb52783e69a7c104. Only DashsceneCanvasBaseline.cs in Samples~/Showcase changes. This component handles -renderer and -pulse. The none branch creates no runtime, so it checks extent and ShouldDraw(false). The painter uses the tick and the existing ShouldDraw decision. CommitPacer has zero cap. The target stays 60 with optimized pacing. No settled host rendering rule found in specification 07. DemoBuild.cs lines 496–497 pin SetGraphicsAPIs to Vulkan. No GLES build switch found in the recipe. A GLES build would require changing the API list. No GLES build attempted.

Unity 6000.3 references, archived under logs/

* [renderFrameInterval](https://docs.unity3d.com/6000.3/Documentation/ScriptReference/Rendering.OnDemandRendering-renderFrameInterval.html) — “Get or set the current frame rate interval.”
* [willCurrentFrameRender](https://docs.unity3d.com/6000.3/Documentation/ScriptReference/Rendering.OnDemandRendering-willCurrentFrameRender.html) — “True if the current frame will be rendered.”
* [effectiveRenderFrameRate](https://docs.unity3d.com/6000.3/Documentation/ScriptReference/Rendering.OnDemandRendering-effectiveRenderFrameRate.html) — “This is an estimate and may not be achieved depending upon the application.”

Use camera events for observed rendering and SurfaceFlinger for presentation. An interval of 60 permits periodic renders. A screenshot taken ten seconds after settling alone cannot prove ten seconds without rendering.

## Pixel 5, 29 December 2026

The driving session built the supplied APK outside the sandbox. The local SHA-256 and installed copy matched 8a6929137ff804b8c1fe4774e6afeeb11ac2bbdd040c307328c5205b6e9f7567. The worktree diff matched the saved patch. The player reported Vulkan on Adreno 620. All accepted cost launches reported surfaces at 2340 × 1080 with pulse off. The painter reports nine affected rectangles with unsupported paint features. The pictures compare the same showcase rendering.

Six paired rounds. Means [minimum, maximum] over rounds. CPU and Unity GPU in ms/s, camera and layer in frames/s, composed and missed in counts per nominal 25 s window. Differences use unrounded inputs. See [tables.txt](tables.txt) for every launch, actual spans, paired spreads and delay records.

| Arm | CPU | GPU | Camera | Composed | Missed | Layer |
|---|---|---|---|---|---|---|
| Painter 1 |442.29 [438.04,445.43]|121.33 [121.02,121.69]|59.990 [59.986,59.995]|1502.83 [1496,1506]|3.83 [0,10]|53.71 [47.78,60.15]|
| Painter 60 |54.10 [51.16,57.14]|2.027 [2.003,2.040]|1.0001 [0.99998,1.00020]|26 [25,27]|25.33 [25,26]|0.926 [0.919,0.959]|
| Painter 60 minus 1 |−388.19|−119.305|−58.990|−1476.83|+21.50|−52.785|
| None 1 |387.22 [378.04,394.29]|36.17 [32.16,41.63]|59.994 [59.991,60.001]|1502 [1493,1507]|4.83 [0,14]|52.24 [41.69,60.15]|
| None 60 |47.66 [38.36,57.98]|0.655 [0.601,0.674]|0.917 [0.500,1.0003]|23.67 [13,27]|22.67 [11,26]|0.860 [0.440,0.962]|
| None 60 minus 1 |−339.57|−35.515|−59.077|−1478.33|+17.83|−51.380|

### What the counters show

* Process CPU includes the player floor. The extra reduction above the floor is 48.62 CPU and 83.79 GPU ms/s. Matched task counters in each threads.txt show painter UnityMain falling from 169.57 to 18.26 ms/s and the sum named UnityGfxDeviceW from 145.99 to 4.73. The player warned that its Render Thread recorder was unavailable.
* Unity GPU time is a single player instrument. The KGSL nodes both returned permission denied. gfxinfo shows the view hierarchy without a Vulkan work total. The separate SurfaceFlinger RenderEngine estimates are 238.82 and 10.71 ms/s for painter, 238.19 and 9.15 for none. These describe compositor timing only.
* At interval 60, 24 camera events typically accompany 1440 unique timing records. The existing GPU log in r1-painter-60-2 reports four readable frames averaging 2.03 ms and 236 unread in its final block. The summed counter agrees in scale. Completed timings can lag the camera and skipped Updates produce no useful per-render GPU duration. Exact submission coverage cannot be established.
* The 60 target and optimized pacing permit roughly 60 Updates/s and 1 render/s. Round six none 60 fell to 30 Updates/s and 0.5 renders/s. Retained under the interval 1 only exclusion. Recent finite SurfaceView timestamps give 58.91 and 1.000 Hz for painter, 59.45 and 0.917 Hz for none, using (count − 1) / span over the last available 20 seconds or less. See logs/crosscheck.txt. This shorter check and the dump's averageFPS differ from layer totalFrames / elapsed. The latter is the registered metric. Legacy missed counts can exceed composed counts. They cannot identify lost document advances.

### Rotation and pictures

Round one painter 60 attempts 0 and 1 and none 1 attempts 0 and 1 were portrait. Painter 60 attempt 0 also spanned only 22 s of totals. The initial script checked rotation once and provisionally accepted two portrait runs. The reserved empty directory in logs/rotation-pause stopped the sequence before none 60. The second none 1 was stopped at drawable readback. A further preflight stopped before launch because the home screen remained portrait. The resumed script reapplied rotation after transitions and verified the Unity extent. Both positions passed on attempt 2. All original logs remain, including intermediate restorations. Only the accepted file selects the measurements.

The accepted pictures show the same surfaces scene. Full-size RGB comparison found zero differing pixels. At interval 60 the preceding totals showed a camera age of 0.913 s, and the camera count changed between the bracketing logs. Periodic rendering prevented a ten-second retention test. See logs/picture-check.txt.

### Advance delay and stopping point

The existing pulse accumulates scaled Time.deltaTime. We used -pulse 4 and required a gap of at least two realtime seconds since needsFrame. The elapsed time to beginCameraRendering includes the advance log itself. Every willCurrentFrameRender readback was True. Interval 1 rendered in the same frameCount every time. Each interval 60 attempt had median frameCount delta +1. A frame count step could take seconds.

Minimum / median / maximum. The last three rows are rejected launch diagnostics only. Differences are relative to interval 1 in periods of 1000/60 ms.

| Interval and attempt | Pairs | Camera ms | Camera difference in periods | Next present proxy ms | Proxy difference in periods |
|---|---:|---|---|---|---|
| 1 initial |20|11.22 / 14.46 / 17.28|reference|1.46 / 15.88 / 31.85|reference|
| 60 initial |9|38.95 / 1715.29 / 2486.19|+1.664 / +102.050 / +148.135|24.04 / 53.75 / 507.02|+1.355 / +2.272 / +28.511|
| 60 retake 1 |9|38.11 / 1643.14 / 1827.71|+1.613 / +97.721 / +108.626|49.87 / 376.29 / 538.00|+2.905 / +21.625 / +30.369|
| 60 retake 2 |11|2.29 / 40.31 / 2140.22|−0.536 / +1.551 / +127.376|6.14 / 53.06 / 999.44|+0.281 / +2.231 / +58.056|

No interval 60 launch reached 20 pairs within 110 s. The session stopped at the retake limit. No pooled sample or accepted comparison. The first interval 60 launch also had a maximum poll gap of 1.228 s. The proxy uses the first finite present within one second after the aligned log timestamp. Median clock brackets were 17–20 ms with centisecond uptime resolution. Earlier queued content can present before the new camera event. The dumps lack a matching content identifier, so the first changed presentation remains unknown.

### Restoration and assessment

All 32 launches have start and end temperatures in tenths of a degree and status in session.log and tables.txt. Thermal status stayed zero. Some thermalservice dumps reported a broken pipe after grep took its first match. All endpoint values were obtained. The phone was awake and locked, 100%, 23.5 °C initially and 25.0 °C finally. Rotation 0, accelerometer rotation 0, stay awake 15, Wi-Fi and zen mode off, no showcase process. The restored APK matched apks/as-found.apk and the initial installed SHA-256 c9c187ba3fd33f1cf2eaf2fa94299c02338444872c0b1cc89ca3d8b2f41f99df. See phone-as-found.txt and phone-as-left.txt.

My reading is that the savings warrant pursuing a production host example. I would hold this policy back until the wake delay is understood. All three interval 60 attempts include a camera delay above 1.8 s. The measurements establish neither energy savings nor reliable response time.
