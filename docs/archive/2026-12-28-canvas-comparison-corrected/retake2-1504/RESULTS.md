# The six rows against the corrected Canvas (story #1504, 2026-12-28): an interim reading for the owner's ruling

**This is a reading. It does not rule on the criterion of epic #1441.** Player: commit `cfff3303` (pull request #1521), no patch. APK sha256
`b1fe55456102dd09c425cf3ae2da5549bec9f3d8c2ae8391fea17f120346b522`. Six rounds, rules in `RULES.md` (part A written before the first launch).

- **By the new rule all six rows are "met", for GPU and for CPU.**
- **On `surfaces` the painter is now above the Canvas on the GPU**: +0.120 ms at rest and +0.059 ms in a transition. Those two rows are met
  only by the allowance A of 0.167 ms. By D1 as on `main`, `surfaces` at rest fails, for GPU and for CPU, and `surfaces` in a transition has no
  GPU result.
- **The change is the Canvas's**: on `surfaces` its GPU mean went down by 0.190 and 0.158 ms, and the painter's moved by +0.013 and +0.001 ms. In a transition the 0.158 ms is
  not more than the two sessions' bands together (0.012 and 0.154 ms), because one Canvas launch of round 4 ran at 30 Hz. Without the two such launches it is 0.183 ms and is more.
- **Two launches of round 4 ran while the compositor composed at about 30 Hz**, and they widen the bands. Without round 4 every verdict of the new
  rule is the same, and `surfaces` in a transition fails D1 as on `main` (+0.082 ms, band 0.016).

## 1. GPU

| scene | state | painter | Canvas | difference | band | new rule | D1 as on main | both means below the refresh period |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 2.045 | 1.925 | +0.120 | 0.086 | met | failed | yes |
| surfaces | transition | 1.985 | 1.926 | +0.059 | 0.154 | met | no result | yes |
| typography | rest | 1.511 | 1.562 | -0.051 | 0.082 | met | met | yes |
| typography | transition | 1.510 | 1.610 | -0.100 | 0.042 | met | met | yes |
| layout | rest | 1.465 | 2.118 | -0.653 | 0.066 | met | met | yes |
| layout | transition | 1.443 | 2.145 | -0.702 | 0.050 | met | met | yes |

Each round:

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | mean | spread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 2.024 | 2.038 | 2.034 | 2.110 | 2.030 | 2.034 | 2.045 | 0.086 |
| surfaces | rest | canvas | 1.920 | 1.924 | 1.918 | 1.934 | 1.930 | 1.926 | 1.925 | 0.016 |
| surfaces | rest | none | 0.696 | 0.698 | 0.698 | 0.698 | 0.690 | 0.680 | 0.693 | 0.018 |
| surfaces | transition | painter | 1.984 | 1.984 | 1.988 | 1.992 | 1.984 | 1.978 | 1.985 | 0.014 |
| surfaces | transition | canvas | 1.910 | 1.904 | 1.898 | 2.048 | 1.902 | 1.894 | 1.926 | 0.154 |
| typography | rest | painter | 1.490 | 1.506 | 1.500 | 1.572 | 1.494 | 1.502 | 1.511 | 0.082 |
| typography | rest | canvas | 1.558 | 1.562 | 1.566 | 1.564 | 1.556 | 1.566 | 1.562 | 0.010 |
| typography | rest | none | 0.700 | 0.694 | 0.696 | 0.696 | 0.690 | 0.686 | 0.694 | 0.014 |
| typography | transition | painter | 1.520 | 1.514 | 1.478 | 1.518 | 1.514 | 1.514 | 1.510 | 0.042 |
| typography | transition | canvas | 1.610 | 1.604 | 1.602 | 1.634 | 1.604 | 1.604 | 1.610 | 0.032 |
| layout | rest | painter | 1.450 | 1.460 | 1.460 | 1.514 | 1.448 | 1.460 | 1.465 | 0.066 |
| layout | rest | canvas | 2.116 | 2.110 | 2.118 | 2.122 | 2.122 | 2.120 | 2.118 | 0.012 |
| layout | rest | none | 0.690 | 0.692 | 0.698 | 0.696 | 0.690 | 0.682 | 0.691 | 0.016 |
| layout | transition | painter | 1.440 | 1.440 | 1.448 | 1.448 | 1.438 | 1.442 | 1.443 | 0.010 |
| layout | transition | canvas | 2.140 | 2.142 | 2.132 | 2.182 | 2.138 | 2.136 | 2.145 | 0.050 |

Painter minus Canvas, each round. On `surfaces` at rest the painter is above in six of six; in a transition in five of six, and the exception is
round 4, whose Canvas launch is one of the two at 30 Hz:

| scene | state | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | +0.104 | +0.114 | +0.116 | +0.176 | +0.100 | +0.108 |
| surfaces | transition | +0.074 | +0.080 | +0.090 | -0.056 | +0.082 | +0.084 |
| typography | rest | -0.068 | -0.056 | -0.066 | +0.008 | -0.062 | -0.064 |
| typography | transition | -0.090 | -0.090 | -0.124 | -0.116 | -0.090 | -0.090 |
| layout | rest | -0.666 | -0.650 | -0.658 | -0.608 | -0.674 | -0.660 |
| layout | transition | -0.700 | -0.702 | -0.684 | -0.734 | -0.700 | -0.694 |

## 2. CPU

Process CPU over the window divided by composed plus missed frames.

| scene | state | painter | Canvas | difference | band | new rule | D1 as on main |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 7.361 | 7.209 | +0.152 | 0.140 | met | failed |
| surfaces | transition | 7.963 | 8.522 | -0.559 | 0.153 | met | met |
| typography | rest | 7.031 | 6.981 | +0.050 | 0.495 | met | met |
| typography | transition | 7.666 | 8.042 | -0.376 | 0.234 | met | met |
| layout | rest | 6.832 | 6.846 | -0.014 | 0.372 | met | met |
| layout | transition | 7.214 | 7.759 | -0.546 | 0.242 | met | met |

Each round:

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | mean | spread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 7.378 | 7.308 | 7.338 | 7.374 | 7.448 | 7.317 | 7.361 | 0.140 |
| surfaces | rest | canvas | 7.261 | 7.184 | 7.223 | 7.224 | 7.175 | 7.188 | 7.209 | 0.086 |
| surfaces | rest | none | 6.290 | 6.339 | 6.207 | 6.220 | 6.332 | 6.430 | 6.303 | 0.223 |
| surfaces | transition | painter | 7.898 | 7.963 | 7.953 | 7.950 | 7.975 | 8.039 | 7.963 | 0.141 |
| surfaces | transition | canvas | 8.492 | 8.519 | 8.562 | 8.602 | 8.508 | 8.448 | 8.522 | 0.153 |
| typography | rest | painter | 7.030 | 6.841 | 7.006 | 7.336 | 7.023 | 6.955 | 7.031 | 0.495 |
| typography | rest | canvas | 7.044 | 6.955 | 7.049 | 6.963 | 6.954 | 6.923 | 6.981 | 0.126 |
| typography | rest | none | 6.224 | 6.231 | 6.150 | 6.087 | 6.228 | 6.275 | 6.199 | 0.188 |
| typography | transition | painter | 7.557 | 7.703 | 7.586 | 7.613 | 7.744 | 7.791 | 7.666 | 0.234 |
| typography | transition | canvas | 7.964 | 8.031 | 8.054 | 8.183 | 8.040 | 7.978 | 8.042 | 0.219 |
| layout | rest | painter | 6.845 | 6.706 | 6.814 | 7.079 | 6.792 | 6.756 | 6.832 | 0.372 |
| layout | rest | canvas | 6.904 | 6.814 | 6.893 | 6.855 | 6.833 | 6.777 | 6.846 | 0.127 |
| layout | rest | none | 6.197 | 6.203 | 6.174 | 6.140 | 6.196 | 6.273 | 6.197 | 0.132 |
| layout | transition | painter | 7.131 | 7.191 | 7.168 | 7.124 | 7.302 | 7.367 | 7.214 | 0.242 |
| layout | transition | canvas | 7.748 | 7.681 | 7.789 | 7.896 | 7.751 | 7.692 | 7.759 | 0.215 |

Painter minus Canvas, each round. `surfaces` at rest is above in six of six:

| scene | state | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | +0.117 | +0.124 | +0.116 | +0.150 | +0.273 | +0.129 |
| surfaces | transition | -0.594 | -0.556 | -0.609 | -0.652 | -0.533 | -0.410 |
| typography | rest | -0.014 | -0.115 | -0.043 | +0.372 | +0.069 | +0.031 |
| typography | transition | -0.407 | -0.328 | -0.468 | -0.570 | -0.296 | -0.187 |
| layout | rest | -0.059 | -0.107 | -0.079 | +0.224 | -0.041 | -0.021 |
| layout | transition | -0.617 | -0.490 | -0.621 | -0.771 | -0.449 | -0.325 |

`surfaces` at rest is 0.015 ms inside the allowance, and 0.012 ms outside the band of D1 as on `main`. The painter's own drift between the sessions
(+0.144 ms on this row) is as large as the difference.

Under the other counts (the verdict differs between composed plus missed and composed alone on some rows, because round 4 has launches with
about half of the frames composed):

| scene | state | count | painter | Canvas | difference | band | new rule | D1 as on main |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | sum | 7.361 | 7.209 | +0.152 | 0.140 | met | failed |
| surfaces | rest | composed | 8.553 | 7.369 | +1.184 | 6.764 | no result | met |
| surfaces | rest | layer | 317.927 | 14.355 | +303.572 | 1843.670 | no result | met |
| surfaces | rest | player | 7.359 | 7.208 | +0.151 | 0.136 | met | failed |
| surfaces | transition | sum | 7.963 | 8.522 | -0.559 | 0.153 | met | met |
| surfaces | transition | composed | 8.064 | 9.877 | -1.812 | 7.558 | met | no result |
| surfaces | transition | layer | 12.430 | 442.929 | -430.499 | 2583.594 | met | no result |
| surfaces | transition | player | 7.962 | 8.522 | -0.559 | 0.150 | met | met |
| typography | rest | sum | 7.031 | 6.981 | +0.050 | 0.495 | met | met |
| typography | rest | composed | 8.095 | 7.041 | +1.053 | 6.442 | no result | met |
| typography | rest | layer | 79.016 | 10.110 | +68.907 | 418.671 | no result | met |
| typography | rest | player | 7.018 | 6.971 | +0.048 | 0.494 | met | met |
| typography | transition | sum | 7.666 | 8.042 | -0.376 | 0.234 | met | met |
| typography | transition | composed | 7.733 | 9.169 | -1.436 | 6.475 | met | no result |
| typography | transition | layer | 10.519 | 71.840 | -61.322 | 355.710 | met | no result |
| typography | transition | player | 7.652 | 8.032 | -0.380 | 0.233 | met | met |
| layout | rest | sum | 6.832 | 6.846 | -0.014 | 0.372 | met | met |
| layout | rest | composed | 7.848 | 6.946 | +0.902 | 6.075 | no result | met |
| layout | rest | layer | 59.170 | 10.707 | +48.463 | 298.103 | no result | met |
| layout | rest | player | 6.831 | 6.846 | -0.015 | 0.372 | met | met |
| layout | transition | sum | 7.214 | 7.759 | -0.546 | 0.242 | met | met |
| layout | transition | composed | 7.277 | 8.873 | -1.596 | 6.279 | met | no result |
| layout | transition | layer | 10.798 | 70.120 | -59.322 | 353.219 | met | no result |
| layout | transition | player | 7.214 | 7.759 | -0.545 | 0.244 | met | met |

## 3. Without round 4

Not part of the rules; computed after the data was seen, to show what the two launches at 30 Hz do.

| scene | state | painter | Canvas | difference | band | new rule | D1 as on main | both means below the refresh period |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 2.032 | 1.924 | +0.108 | 0.014 | met | failed | yes |
| surfaces | transition | 1.984 | 1.902 | +0.082 | 0.016 | met | failed | yes |
| typography | rest | 1.498 | 1.562 | -0.063 | 0.016 | met | met | yes |
| typography | transition | 1.508 | 1.605 | -0.097 | 0.042 | met | met | yes |
| layout | rest | 1.456 | 2.117 | -0.662 | 0.012 | met | met | yes |
| layout | transition | 1.442 | 2.138 | -0.696 | 0.010 | met | met | yes |

| scene | state | painter | Canvas | difference | band | new rule | D1 as on main |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 7.358 | 7.206 | +0.152 | 0.140 | met | failed |
| surfaces | transition | 7.966 | 8.506 | -0.540 | 0.141 | met | met |
| typography | rest | 6.971 | 6.985 | -0.014 | 0.189 | met | met |
| typography | transition | 7.676 | 8.013 | -0.337 | 0.234 | met | met |
| layout | rest | 6.783 | 6.844 | -0.061 | 0.139 | met | met |
| layout | transition | 7.232 | 7.732 | -0.500 | 0.236 | met | met |

## 4. Against the last session

The painter is the same code in both sessions, so its movement is the session drift.

GPU. Drift -0.005 to +0.013 ms with all rounds, and -0.007 to +0.010 ms without round 4:

| scene | state | painter last | painter now | painter drift | larger painter spread | Canvas last | Canvas now | Canvas movement | larger Canvas spread | Canvas movement minus painter drift | difference last | difference now |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 2.032 | 2.045 | +0.013 | 0.086 | 2.115 | 1.925 | -0.190 | 0.022 | -0.203 | -0.083 | +0.120 |
| surfaces | transition | 1.984 | 1.985 | +0.001 | 0.014 | 2.084 | 1.926 | -0.158 | 0.154 | -0.159 | -0.100 | +0.059 |
| typography | rest | 1.505 | 1.511 | +0.006 | 0.082 | 1.561 | 1.562 | +0.001 | 0.010 | -0.005 | -0.056 | -0.051 |
| typography | transition | 1.498 | 1.510 | +0.012 | 0.044 | 1.601 | 1.610 | +0.009 | 0.032 | -0.003 | -0.103 | -0.100 |
| layout | rest | 1.459 | 1.465 | +0.006 | 0.066 | 2.124 | 2.118 | -0.006 | 0.012 | -0.012 | -0.665 | -0.653 |
| layout | transition | 1.448 | 1.443 | -0.005 | 0.010 | 2.136 | 2.145 | +0.009 | 0.050 | +0.014 | -0.688 | -0.702 |

CPU. The painter's drift is positive on every row, +0.074 to +0.192 ms. The Canvas moved by -0.026 to +0.107 ms, so the drift is not common to both on
the rows at rest, nor on `surfaces` in a transition (+0.093 against -0.026 ms):

| scene | state | painter last | painter now | painter drift | larger painter spread | Canvas last | Canvas now | Canvas movement | larger Canvas spread | Canvas movement minus painter drift | difference last | difference now |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 7.217 | 7.361 | +0.144 | 0.140 | 7.190 | 7.209 | +0.019 | 0.194 | -0.125 | +0.027 | +0.152 |
| surfaces | transition | 7.870 | 7.963 | +0.093 | 0.181 | 8.548 | 8.522 | -0.026 | 0.153 | -0.119 | -0.678 | -0.559 |
| typography | rest | 6.900 | 7.031 | +0.131 | 0.495 | 6.928 | 6.981 | +0.053 | 0.288 | -0.078 | -0.028 | +0.050 |
| typography | transition | 7.573 | 7.666 | +0.093 | 0.234 | 7.935 | 8.042 | +0.107 | 0.219 | +0.014 | -0.362 | -0.376 |
| layout | rest | 6.640 | 6.832 | +0.192 | 0.372 | 6.782 | 6.846 | +0.064 | 0.133 | -0.128 | -0.142 | -0.014 |
| layout | transition | 7.140 | 7.214 | +0.074 | 0.242 | 7.663 | 7.759 | +0.096 | 0.215 | +0.023 | -0.523 | -0.546 |

## 5. Missed frames and intervals above 17 ms

They select nothing. The layer's histogram loses records in windows with missed frames, so the two histograms differ.

| scene | state | renderer | window | missed by round | missed | composed | layer histogram | display histogram |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 25 s | 5 47 17 720 5 8 | 802 | 8251 | 37 of 5309 (0.70 %) | 803 of 8239 (9.75 %) |
| surfaces | rest | painter | 10 s | 2 2 2 0 35 0 | 41 | 3580 | 11 of 2888 (0.38 %) | 41 of 3568 (1.15 %) |
| surfaces | rest | canvas | 25 s | 3 34 4 55 74 24 | 194 | 8853 | 51 of 5520 (0.92 %) | 194 of 8841 (2.19 %) |
| surfaces | rest | canvas | 10 s | 0 0 4 3 37 0 | 44 | 3577 | 6 of 3082 (0.19 %) | 43 of 3565 (1.21 %) |
| surfaces | transition | painter | 25 s | 11 16 14 35 30 7 | 113 | 8936 | 44 of 6043 (0.73 %) | 112 of 8924 (1.26 %) |
| surfaces | transition | painter | 10 s | 3 3 0 6 28 0 | 40 | 3581 | 10 of 2947 (0.34 %) | 38 of 3569 (1.06 %) |
| surfaces | transition | canvas | 25 s | 47 21 1 698 50 3 | 820 | 8236 | 34 of 5353 (0.64 %) | 823 of 8224 (10.01 %) |
| surfaces | transition | canvas | 10 s | 0 22 0 2 32 0 | 56 | 3567 | 12 of 2856 (0.42 %) | 58 of 3555 (1.63 %) |
| typography | rest | painter | 25 s | 1 31 9 685 10 11 | 747 | 8302 | 37 of 5704 (0.65 %) | 753 of 8290 (9.08 %) |
| typography | rest | painter | 10 s | 2 8 2 2 6 0 | 20 | 3604 | 6 of 3154 (0.19 %) | 15 of 3592 (0.42 %) |
| typography | rest | canvas | 25 s | 2 21 1 31 7 15 | 77 | 8985 | 39 of 6671 (0.58 %) | 82 of 8973 (0.91 %) |
| typography | rest | canvas | 10 s | 12 0 3 1 5 0 | 21 | 3600 | 7 of 3080 (0.23 %) | 20 of 3588 (0.56 %) |
| typography | transition | painter | 25 s | 18 7 8 19 12 15 | 79 | 8968 | 39 of 6662 (0.59 %) | 84 of 8956 (0.94 %) |
| typography | transition | painter | 10 s | 2 1 1 0 0 2 | 6 | 3616 | 5 of 3336 (0.15 %) | 6 of 3604 (0.17 %) |
| typography | transition | canvas | 25 s | 56 5 1 657 25 2 | 746 | 8309 | 39 of 5351 (0.73 %) | 754 of 8297 (9.09 %) |
| typography | transition | canvas | 10 s | 0 4 0 4 76 1 | 85 | 3537 | 8 of 2881 (0.28 %) | 85 of 3525 (2.41 %) |
| layout | rest | painter | 25 s | 2 37 10 680 9 9 | 747 | 8320 | 34 of 5485 (0.62 %) | 747 of 8308 (8.99 %) |
| layout | rest | painter | 10 s | 2 1 5 1 3 1 | 13 | 3609 | 6 of 2960 (0.20 %) | 9 of 3597 (0.25 %) |
| layout | rest | canvas | 25 s | 13 23 5 32 43 15 | 131 | 8946 | 44 of 5949 (0.74 %) | 128 of 8934 (1.43 %) |
| layout | rest | canvas | 10 s | 2 1 5 15 32 0 | 55 | 3568 | 13 of 2660 (0.49 %) | 53 of 3556 (1.49 %) |
| layout | transition | painter | 25 s | 20 17 10 16 14 2 | 79 | 8984 | 43 of 6185 (0.70 %) | 83 of 8972 (0.93 %) |
| layout | transition | painter | 10 s | 2 2 1 1 4 0 | 10 | 3612 | 4 of 3198 (0.13 %) | 8 of 3600 (0.22 %) |
| layout | transition | canvas | 25 s | 25 17 4 660 54 8 | 768 | 8306 | 40 of 5231 (0.76 %) | 770 of 8294 (9.28 %) |
| layout | transition | canvas | 10 s | 3 11 0 7 3 0 | 24 | 3601 | 8 of 2954 (0.27 %) | 24 of 3589 (0.67 %) |

- **The 30 Hz state.** In `r4-transition-canvas`, `r4-rest-painter` and the floor `r6-rest-none` about half of the frames were missed (657 to 720 of about 1510
  an entry), and most intervals were 33 ms. A fourth
  launch, of the cadence, was in the same state: `c6-transition-1`, with 292 to 299 frames missed of 603 to 605 in each of its four windows of 10 s. It was refused for another
  reason (section 6). The last session had one such launch, the floor of its round 6. The GPU means of the two launches of round 4 are
  higher than in the other rounds, by 0.03 to 0.15 ms on every scene. The cause is not known. Every frame of every launch was composed by the GPU
  (`clientCompositionFrames`), so that does not tell the two states apart.

## 6. What did not go as planned

- **Round 6 stopped twice in my reader, not in the player.** The compositor's dump had no record of the player's layer, first in `c6-transition` (cadence, taken again;
  the first is in `logs/refused/c6-transition-1`), then in the floor `r6-rest-none` (kept). `RULES.md` has two dated additions. The GPU and CPU quantities do
  not need that record. The second addition replaces the first: no launch is refused for it.
- **I restored the phone too early** after the first stop: the earlier APK was installed and the phone slept once and woke. The measured APK was then installed again, with its hash
  checked. Round 6 was taken whole after that break of about one minute and a half.
- Refused by a rule of values or frames: none. Player errors, exceptions, shader or keyword lines: none in 49 device logs (`extra.txt`).
- Two stops of the last session were removed before the first launch (`RULES.md`, part A, 10), because the new rulings replace them.

## 7. Checks and state

- **The Canvas is the corrected one**: in `logs/shots-canvas/surfaces.png` the stroked squares show their gradient and the two clipped nodes are circles. Pixels more than 2
  levels from the painter's: 217539 before, 44257 now. The painter's pictures are equal to the last session's (0 pixels). `pictures.txt`.
- battery 24.5 to 25.8 C over 84 readings; thermal values ['0']; pauses 0. The last session read 21.4 to 23.7 C, and its rules set no limit in degrees. Wi-Fi was off at every check.
- Phone as found: keyguard showing, without a credential, step 2a's APK (`c9c187ba...`). Left the same (`phone-as-found.txt`, `phone-as-left.txt`); only times, temperature,
  load, log buffers and the install directory differ. The device log was cleared. Compositor statistics were disabled at the end; whether they were on when found was not read.
- The scratch worktree held only `target/` and was removed. `scripts/frame-table.py` is a copy of the tool's file, so that the tables can be computed again.
- Not verified: the clocks of the GPU and the CPU, the cause of the 30 Hz state, the cause of the painter's CPU drift, any other phone.
