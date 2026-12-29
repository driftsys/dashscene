# Pixel 5 wake measurements for #1522

Vulkan, painter, surfaces. A uses optimized frame pacing. B disables it. Boost uses A. All times use Unity realtime unless marked epoch. Camera begin measures rendering. No buffer identity links these observations to visible presentation.

## Delay distributions

Each row gives count and minimum / median / nearest-rank p90 / maximum. Seen measures deadline to Update. Camera and ten measure from that Update to first camera and start of ten nominal 60 Hz renders. Pre and post give the largest Update gap in each three-second window. Settled pools individual idle gaps. See [rules](RULES.md) and [raw tables](tables.txt).

|Launch|Metric|Count|ms|60 Hz periods|
|---|---|---:|---|---|
|delay-a-1|seen|20/20|0.1455 / 6.6515 / 12.4492 / 15.7783|0.0087 / 0.3991 / 0.7470 / 0.9467|
|delay-a-1|camera|20/20|12.2502 / 13.6029 / 15.3992 / 15.9702|0.7350 / 0.8162 / 0.9240 / 0.9582|
|delay-a-1|ten|20/20|12.2502 / 13.6029 / 15.3992 / 15.9702|0.7350 / 0.8162 / 0.9240 / 0.9582|
|delay-a-1|pre|20/20|19.5989 / 20.8945 / 21.7746 / 22.8516|1.1759 / 1.2537 / 1.3065 / 1.3711|
|delay-a-1|post|20/20|18.7838 / 20.9864 / 22.6170 / 24.7536|1.1270 / 1.2592 / 1.3570 / 1.4852|
|delay-a-1|settled|5052|11.0996 / 16.6738 / 17.8407 / 34.2968|0.6660 / 1.0004 / 1.0704 / 2.0578|
|delay-a-2|seen|20/20|0.1211 / 18.6533 / 32.3724 / 33.4937|0.0073 / 1.1192 / 1.9423 / 2.0096|
|delay-a-2|camera|20/20|2.1127 / 22.8919 / 31.1503 / 40.0578|0.1268 / 1.3735 / 1.8690 / 2.4035|
|delay-a-2|ten|20/20|54.1666 / 87.7046 / 113.6235 / 241.2526|3.2500 / 5.2623 / 6.8174 / 14.4752|
|delay-a-2|pre|20/20|34.0988 / 36.0268 / 38.9906 / 84.5345|2.0459 / 2.1616 / 2.3394 / 5.0721|
|delay-a-2|post|20/20|34.0836 / 40.7352 / 72.8624 / 73.9388|2.0450 / 2.4441 / 4.3717 / 4.4363|
|delay-a-2|settled|4958|0.4277 / 16.9892 / 33.5751 / 84.5345|0.0257 / 1.0194 / 2.0145 / 5.0721|
|delay-a-4|seen|20/20|0.3116 / 33.4321 / 112.7979 / 121.9319|0.0187 / 2.0059 / 6.7679 / 7.3159|
|delay-a-4|camera|20/20|1.8352 / 55.2039 / 129.4069 / 135.3016|0.1101 / 3.3122 / 7.7644 / 8.1181|
|delay-a-4|ten|20/20|115.6675 / 171.0109 / 264.6140 / 265.4578|6.9400 / 10.2607 / 15.8768 / 15.9275|
|delay-a-4|pre|20/20|66.5881 / 69.5290 / 141.5768 / 164.6767|3.9953 / 4.1717 / 8.4946 / 9.8806|
|delay-a-4|post|20/20|121.8109 / 145.4681 / 216.2294 / 250.3409|7.3087 / 8.7281 / 12.9738 / 15.0205|
|delay-a-4|settled|4231|0.2521 / 0.9472 / 65.5593 / 250.3409|0.0151 / 0.0568 / 3.9336 / 15.0205|
|delay-a-6|seen|20/20|0.8290 / 67.4427 / 133.6620 / 160.9122|0.0497 / 4.0466 / 8.0197 / 9.6547|
|delay-a-6|camera|20/20|1.7577 / 87.6074 / 177.0472 / 195.5199|0.1055 / 5.2564 / 10.6228 / 11.7312|
|delay-a-6|ten|20/20|82.7788 / 235.5862 / 242.4480 / 294.2510|4.9667 / 14.1352 / 14.5469 / 17.6551|
|delay-a-6|pre|20/20|99.3689 / 100.5533 / 202.4625 / 209.6712|5.9621 / 6.0332 / 12.1478 / 12.5803|
|delay-a-6|post|20/20|204.5240 / 236.7705 / 266.6975 / 282.0096|12.2714 / 14.2062 / 16.0018 / 16.9206|
|delay-a-6|settled|4478|0.2373 / 0.8258 / 95.7413 / 282.0096|0.0142 / 0.0495 / 5.7445 / 16.9206|
|delay-a-12|seen|20/20|0.6104 / 108.8863 / 247.4433 / 269.5203|0.0366 / 6.5332 / 14.8466 / 16.1712|
|delay-a-12|camera|20/20|37.5571 / 264.2927 / 395.6512 / 397.4725|2.2534 / 15.8576 / 23.7391 / 23.8484|
|delay-a-12|ten|20/20|220.5342 / 368.0190 / 493.0504 / 495.8169|13.2321 / 22.0811 / 29.5830 / 29.7490|
|delay-a-12|pre|20/20|196.1681 / 284.4537 / 400.1175 / 405.8864|11.7701 / 17.0672 / 24.0071 / 24.3532|
|delay-a-12|post|20/20|486.9689 / 523.0152 / 556.8001 / 561.9492|29.2181 / 31.3809 / 33.4080 / 33.7170|
|delay-a-12|settled|3946|0.2335 / 0.7146 / 2.0808 / 561.9492|0.0140 / 0.0429 / 0.1248 / 33.7170|
|delay-a-60|seen|20/20|0.1389 / 416.7214 / 1340.8050 / 2354.7363|0.0083 / 25.0033 / 80.4483 / 141.2842|
|delay-a-60|camera|20/20|4.8231 / 992.3433 / 1417.6203 / 1998.5757|0.2894 / 59.5406 / 85.0572 / 119.9145|
|delay-a-60|ten|20/20|1022.5220 / 2001.0873 / 2091.5092 / 2978.9528|61.3513 / 120.0652 / 125.4906 / 178.7372|
|delay-a-60|pre|20/20|955.0556 / 978.3148 / 2876.3752 / 2983.0399|57.3033 / 58.6989 / 172.5825 / 178.9824|
|delay-a-60|post|20/20|908.6809 / 1000.2017 / 2874.1274 / 2918.6034|54.5209 / 60.0121 / 172.4476 / 175.1162|
|delay-a-60|settled|3240|0.2298 / 0.4496 / 0.8123 / 2983.0399|0.0138 / 0.0270 / 0.0487 / 178.9824|

## Votes and phase

- delay-a-1 had 335 polls, maximum spacing 0.5202 s. First matching bucket only, Hz with counts {None: 1, 60.0: 334} (None means unavailable). Frame modulo interval with counts {0: 20}. Scheduled phases in seconds within the Unity second follow in order. 0.0976, 0.4374, 0.0827, 0.8447, 0.3366, 0.5716, 0.6671, 0.1930, 0.4744, 0.4969, 0.9129, 0.2860, 0.2564, 0.2211, 0.5708, 0.3884, 0.8342, 0.6609, 0.1507, 0.4014
- delay-a-2 had 326 polls, maximum spacing 0.4796 s. First matching bucket only, Hz with counts {None: 1, 30.0: 325} (None means unavailable). Frame modulo interval with counts {0: 20}. Scheduled phases in seconds within the Unity second follow in order. 0.0777, 0.4112, 0.0586, 0.8202, 0.3028, 0.5215, 0.6089, 0.1514, 0.4325, 0.4628, 0.8698, 0.2604, 0.2281, 0.1745, 0.5428, 0.3762, 0.8371, 0.6494, 0.1384, 0.3978
- delay-a-4 had 320 polls, maximum spacing 0.4852 s. First matching bucket only, Hz with counts {None: 1, 15.0: 64, 60.0: 255} (None means unavailable). Frame modulo interval with counts {0: 20}. Scheduled phases in seconds within the Unity second follow in order. 0.1000, 0.4438, 0.0740, 0.8096, 0.2906, 0.5230, 0.5888, 0.0823, 0.3608, 0.4640, 0.8132, 0.1694, 0.1223, 0.0787, 0.4373, 0.2386, 0.6638, 0.4410, 0.8900, 0.1472
- delay-a-6 had 323 polls, maximum spacing 0.4576 s. First matching bucket only, Hz with counts {None: 2, 10.0: 313, 60.0: 8} (None means unavailable). Frame modulo interval with counts {0: 19, 2: 1}. Scheduled phases in seconds within the Unity second follow in order. 0.0881, 0.4699, 0.1553, 0.9187, 0.5562, 0.7432, 0.8990, 0.4738, 0.7208, 0.8263, 0.3233, 0.6955, 0.5995, 0.5459, 0.8456, 0.6618, 0.1150, 0.9413, 0.4115, 0.5782
- delay-a-12 had 337 polls, maximum spacing 0.4432 s. First matching bucket only, Hz with counts {None: 4, 5.0: 28, 60.0: 305} (None means unavailable). Frame modulo interval with counts {0: 19, 5: 1}. Scheduled phases in seconds within the Unity second follow in order. 0.0656, 0.8645, 0.7776, 0.7478, 0.5460, 0.8412, 0.9093, 0.5515, 0.8989, 0.0353, 0.7363, 0.5412, 0.6783, 0.6757, 0.1430, 0.0286, 0.4723, 0.4154, 0.8527, 0.2199
- delay-a-60 had 436 polls, maximum spacing 0.3975 s. First matching bucket only, Hz with counts {None: 26, 60.0: 410} (None means unavailable). Frame modulo interval with counts {0: 19, 59: 1}. Scheduled phases in seconds within the Unity second follow in order. 0.0954, 0.5773, 0.8558, 0.2010, 0.1419, 0.2588, 0.1918, 0.8133, 0.9950, 0.7935, 0.2489, 0.3374, 0.2925, 0.2867, 0.8869, 0.3978, 0.3022, 0.8232, 0.6565, 0.6470

## Costs

Arithmetic means [range] in ms/s and frames/s. GPU uses summed completed Unity timings with pipeline lag. Boost has one window.

|Interval|CPU|GPU|Camera|Updates|
|---|---|---|---|---|
| 1 | 435.490671 [434.998165, 435.935443]|121.896887 [121.520645, 122.198224]|59.989160 [59.986809, 59.990410]|59.989160 [59.986809, 59.990410] |
| 2 | 256.387980 [252.604486, 259.045775]|44.717873 [44.535444, 45.050426]|29.997592 [29.996663, 29.998973]|60.022155 [59.994283, 60.038430] |
| 4 | 130.565053 [73.995252, 159.397741]|27.231129 [19.065022, 31.371894]|12.002045 [6.007385, 14.999980]|48.008181 [24.029539, 59.999921] |
| 6 | 110.054347 [65.126582, 134.721025]|17.915600 [13.455771, 20.195852]|7.923643 [3.771228, 10.000385]|47.596059 [22.627367, 60.117344] |
| 12 | 77.110859 [49.512026, 91.085670]|8.812043 [6.211295, 10.115527]|3.941696 [1.824693, 5.000368]|47.300352 [21.896316, 60.004415] |
| 60 | 55.724919 [55.215971, 56.378490]|2.028673 [2.024597, 2.033367]|1.000074 [1.000000, 1.000114]|60.004465 [60.000029, 60.006864] |

## Comparison with Wave 19

- 1 cpu changed by -6.80229926, current mean outside previous range [438.04430122, 445.42874432].
- 1 gpu changed by +0.56513715, current mean outside previous range [121.02157878, 121.69211514].
- 1 render changed by -0.00111224, current mean inside previous range [59.98649693, 59.99504584].
- 60 cpu changed by +1.62011267, current mean inside previous range [51.16202623, 57.14344054].
- 60 gpu changed by +0.00205715, current mean inside previous range [2.00290854, 2.03990212].
- 60 render changed by -0.00003181, current mean inside previous range [0.99998116, 1.00020086].

## Session limits and interpretation

The frozen protocol stopped after three discontinuous boost logs. The candidate requested Application.targetFrameRate 3600 while settled and 60 while drawing, based on the Unity effectiveRenderFrameRate reference and previous vote dumps identified in RULES.md. All attempts read back both targets. See [continuity checks](logs/continuity.txt). The missing Updates prevent a valid latency estimate. No boost cost or B measurement followed. The relative roles of optimized pacing and compositor throttling remain unresolved.

The interval-60 cost windows show a 1 Hz layer vote. [All poll records](votes.csv) include multiple accumulated buckets per layer. [Counts](logs/vote-counts.txt) group votes present together per poll, with an empty tuple for unavailable. The first bucket in tables.txt cannot establish the vote at a particular instant. Despite randomized deadlines, 19 of 20 accepted interval-60 stimuli fired on frame multiples of 60. The median wait to observe a deadline was 416.72 ms before camera delay began.

A60 delay attempt 0 had a 4846 ms gap ending at frame 1020. No gap started in the preceding three seconds, leaving the registered maximum undefined. Attempt 1 passed. This exclusion can understate severe stalls. Round two interval 60 cost attempts 0 and 1 had 21.9975 and 21.6636 s of totals. Attempt 2 passed. All other standard windows passed first time. Low rates at 4, 6 and 12 remain in the means.

The original APK was pulled, verified, reinstalled and verified again. See [start](phone-as-found.txt), [end](phone-as-left.txt), [session](session.log) and [accepted launches](accepted).

## APK B

Optimized frame pacing off, Vulkan, surfaces, painter. SHA-256 `25c621e697b557340eb771b172e3e84c21d88d4e6ba7a7f5ca08696cc0446039`. Only B ran in Part 3. Boost remains closed with no valid result. See [accepted attempts](b-accepted).

Values give minimum / median / p90 / maximum under the [frozen rules](RULES.md). Camera measures Update entry to camera begin. Seen measures the preceding wait from deadline to Update.

|Interval|Metric|Count|ms|60 Hz periods|
|---|---|---:|---|---|
|1|seen|20/20|0.5583 / 5.9825 / 13.3999 / 16.3878|0.0335 / 0.3590 / 0.8040 / 0.9833|
|1|camera|20/20|9.0006 / 13.3595 / 14.5718 / 17.5559|0.5400 / 0.8016 / 0.8743 / 1.0534|
|1|ten|20/20|9.0006 / 13.3595 / 14.7672 / 214.9782|0.5400 / 0.8016 / 0.8860 / 12.8987|
|1|pre|20/20|22.0675 / 31.2532 / 34.0140 / 43.0143|1.3240 / 1.8752 / 2.0408 / 2.5809|
|1|post|20/20|20.7546 / 31.5184 / 38.5413 / 40.1800|1.2453 / 1.8911 / 2.3125 / 2.4108|
|1|settled|4991|9.1477 / 16.7379 / 19.1234 / 43.0143|0.5489 / 1.0043 / 1.1474 / 2.5809|
|60|seen|20/20|0.0444 / 262.1095 / 686.3155 / 871.4053|0.0027 / 15.7266 / 41.1789 / 52.2843|
|60|camera|20/20|2.0755 / 3.1718 / 4.4895 / 5.5618|0.1245 / 0.1903 / 0.2694 / 0.3337|
|60|ten|20/20|2.2347 / 3.5495 / 133.2883 / 280.9564|0.1341 / 0.2130 / 7.9973 / 16.8574|
|60|pre|20/20|956.8587 / 978.0883 / 987.8378 / 991.4940|57.4115 / 58.6853 / 59.2703 / 59.4896|
|60|post|20/20|997.4490 / 1001.1101 / 1001.9298 / 1004.3149|59.8469 / 60.0666 / 60.1158 / 60.2589|
|60|settled|3797|0.2277 / 0.5744 / 0.8695 / 1004.3149|0.0137 / 0.0345 / 0.0522 / 60.2589|

- Interval 1 had 290 polls with maximum spacing 0.5899 s. Frame residues and counts were `{0: 20}`.
- Interval 60 had 281 polls with maximum spacing 0.4767 s. Frame residues and counts were `{0: 19, 52: 1}`.

[Poll counts](logs/b-vote-counts.txt) include all accumulated buckets. An empty tuple means unavailable. [Every bucket](b-votes.csv) and [scheduled phases](tables.txt) are retained. The settled vote below comes from the cost dump.

One window per interval. CPU and Unity GPU in ms/s. Each value is the single observation, so mean, minimum and maximum coincide.

|Interval|Vote Hz|CPU|GPU|Camera/s|Updates/s|Wall s|Unity s|
|---|---|---|---|---|---|---|---|
|1|0.0|368.737548|121.847839|57.718097|57.718097|25.031354|24.325126|
|60|0.0|66.370378|3.438516|0.999837|59.990203|25.011158|24.003920|

At interval 60, A versus B gave median / p90 / maximum camera delays of 992.34 / 1417.62 / 1998.58 versus 3.17 / 4.49 / 5.56 ms. The longest settled gap fell from 2983.04 to 1004.31 ms. Deadlines still waited up to 871.41 ms for B to observe them. Both launches observed 19 of 20 stimuli on multiples of 60. A averaged 55.72 CPU and 2.03 GPU ms/s across three windows at 1.000074 renders/s. B used more of both in its one window.

**Inference.** The extra wait after Update tracks optimized pacing or the 1 Hz layer vote it produces. Disabling pacing also changed the vote to 0.00 Hz with undefined compatibility in both cost dumps and every readable delay poll. This leaves the pacing library and compositor response confounded. The remaining one-second Update stalls need neither optimized pacing nor an explicit 1 Hz vote, consistent with Unity waiting for the next scheduled render. These logs do not identify a blocking call or measure visible response.

All four attempts passed without retakes. [Cross-checks](logs/b-check.txt) reproduced camera delays, maximum settled gaps and costs. The [original APK](apks/b-as-found.sha256) was restored and hash-verified. [Initial](b-phone-as-found.txt) and [final](b-phone-as-left.txt) settings, wake and lock state match. Battery ended at 100%, 26.4 °C, thermal status zero.
