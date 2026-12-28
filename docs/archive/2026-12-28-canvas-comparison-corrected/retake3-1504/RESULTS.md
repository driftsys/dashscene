# `surfaces` at rest, twelve rounds (story #1504, 2026-12-28): a reading, not a ruling

Player: commit `cfff3303` (pull request #1521), the APK of the last session, sha256 `b1fe55456102dd09c425cf3ae2da5549bec9f3d8c2ae8391fea17f120346b522`.
Rules: `RULES.md`, part A, written before the first launch and not changed since. A = 1 % of the refresh period = 0.1667 ms.

- **GPU: met.** The painter is above the Canvas by 0.107 ms (standard error 0.001), in 12 of 12 rounds.
- **CPU: met.** The painter is above by 0.095 ms (standard error 0.019), in 11 of 12 rounds. The exception is round 4, at -0.001 ms.
- **SUM: no result.** The painter is above by 0.202 ms (standard error 0.019), in 12 of 12 rounds. The mean is above A by 0.036 ms, which is 1.92 standard
  errors, so it is not above A by more than two standard errors. It is not above A by more than the band (0.205 ms) either.
- **"Met" means inside the allowance, not equal**: the painter costs more than the Canvas in each of the three quantities.
- **No launch met the 30 Hz test, and none was refused or retaken.** The 36 timed launches composed 58.3 to 60.2 frames per second.


### surfaces at rest, each round, ms (CPU: process CPU over composed plus missed frames)

| round | first | GPU painter | GPU Canvas | GPU difference | CPU painter | CPU Canvas | CPU difference | SUM painter | SUM Canvas | SUM difference |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | painter | 2.030 | 1.924 | +0.106 | 7.277 | 7.210 | +0.067 | 9.307 | 9.134 | +0.173 |
| 2 | Canvas | 2.030 | 1.922 | +0.108 | 7.331 | 7.213 | +0.118 | 9.361 | 9.135 | +0.226 |
| 3 | painter | 2.022 | 1.920 | +0.102 | 7.380 | 7.135 | +0.245 | 9.402 | 9.055 | +0.347 |
| 4 | Canvas | 2.032 | 1.926 | +0.106 | 7.165 | 7.166 | -0.001 | 9.197 | 9.092 | +0.105 |
| 5 | painter | 2.032 | 1.922 | +0.110 | 7.197 | 7.182 | +0.015 | 9.229 | 9.104 | +0.125 |
| 6 | Canvas | 2.032 | 1.924 | +0.108 | 7.272 | 7.219 | +0.053 | 9.304 | 9.143 | +0.161 |
| 7 | painter | 2.030 | 1.922 | +0.108 | 7.233 | 7.138 | +0.094 | 9.263 | 9.060 | +0.202 |
| 8 | Canvas | 2.024 | 1.920 | +0.104 | 7.360 | 7.209 | +0.151 | 9.384 | 9.129 | +0.255 |
| 9 | painter | 2.034 | 1.924 | +0.110 | 7.253 | 7.135 | +0.118 | 9.287 | 9.059 | +0.228 |
| 10 | Canvas | 2.026 | 1.926 | +0.100 | 7.315 | 7.224 | +0.091 | 9.341 | 9.150 | +0.191 |
| 11 | painter | 2.034 | 1.922 | +0.112 | 7.260 | 7.132 | +0.128 | 9.294 | 9.054 | +0.240 |
| 12 | Canvas | 2.030 | 1.916 | +0.114 | 7.271 | 7.212 | +0.059 | 9.301 | 9.128 | +0.173 |

### Paired differences, painter minus Canvas, ms; A = 0.1667

| quantity | painter mean | Canvas mean | mean difference | standard deviation | standard error | painter above | least | greatest | painter spread | Canvas spread | band | verdict | mean minus A | the same in SE | against A |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| GPU | 2.030 | 1.922 | +0.107 | 0.004 | 0.001 | 12 of 12 | +0.100 | +0.114 | 0.012 | 0.010 | 0.012 | met | -0.059 | -51.00 | below A by more than 2 SE |
| CPU | 7.276 | 7.181 | +0.095 | 0.065 | 0.019 | 11 of 12 | -0.001 | +0.245 | 0.215 | 0.092 | 0.215 | met | -0.072 | -3.80 | below A by more than 2 SE |
| SUM | 9.306 | 9.104 | +0.202 | 0.064 | 0.019 | 12 of 12 | +0.105 | +0.347 | 0.205 | 0.096 | 0.205 | no result | +0.036 | +1.92 | within 2 SE of A |

### The floor, ms

| round | GPU | CPU | SUM |
| --- | --- | --- | --- |
| 1 | 0.690 | 6.350 | 7.040 |
| 2 | 0.690 | 6.426 | 7.116 |
| 3 | 0.690 | 6.343 | 7.033 |
| 4 | 0.690 | 6.267 | 6.957 |
| 5 | 0.692 | 6.228 | 6.920 |
| 6 | 0.690 | 6.310 | 7.000 |
| 7 | 0.690 | 6.322 | 7.012 |
| 8 | 0.692 | 6.246 | 6.938 |
| 9 | 0.690 | 6.227 | 6.917 |
| 10 | 0.690 | 6.268 | 6.958 |
| 11 | 0.690 | 6.187 | 6.877 |
| 12 | 0.690 | 6.242 | 6.932 |
| mean | 0.690 | 6.285 | 6.975 |

### By order (not in the rules; selects nothing): odd rounds, painter first

| quantity | painter mean | Canvas mean | mean difference | standard deviation | standard error | painter above | least | greatest | painter spread | Canvas spread | band | verdict | mean minus A | the same in SE | against A |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| GPU | 2.030 | 1.922 | +0.108 | 0.004 | 0.001 | 6 of 6 | +0.102 | +0.112 | 0.012 | 0.004 | 0.012 | met | -0.059 | -40.17 | below A by more than 2 SE |
| CPU | 7.267 | 7.155 | +0.111 | 0.077 | 0.031 | 6 of 6 | +0.015 | +0.245 | 0.183 | 0.078 | 0.183 | met | -0.055 | -1.76 | within 2 SE of A |
| SUM | 9.297 | 9.078 | +0.219 | 0.075 | 0.031 | 6 of 6 | +0.125 | +0.347 | 0.173 | 0.080 | 0.173 | no result | +0.053 | +1.72 | within 2 SE of A |

### By order (not in the rules; selects nothing): even rounds, Canvas first

| quantity | painter mean | Canvas mean | mean difference | standard deviation | standard error | painter above | least | greatest | painter spread | Canvas spread | band | verdict | mean minus A | the same in SE | against A |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| GPU | 2.029 | 1.922 | +0.107 | 0.005 | 0.002 | 6 of 6 | +0.100 | +0.114 | 0.008 | 0.010 | 0.010 | met | -0.060 | -31.43 | below A by more than 2 SE |
| CPU | 7.286 | 7.207 | +0.078 | 0.053 | 0.022 | 5 of 6 | -0.001 | +0.151 | 0.195 | 0.058 | 0.195 | met | -0.088 | -4.05 | below A by more than 2 SE |
| SUM | 9.315 | 9.129 | +0.185 | 0.052 | 0.021 | 6 of 6 | +0.105 | +0.255 | 0.187 | 0.058 | 0.187 | no result | +0.018 | +0.87 | within 2 SE of A |

### Frames of the 25 s window

| round | renderer | composed | missed | composed per second | intervals of 17 ms and more (display) | GPU windows | unread GPU frames |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | painter | 1496 | 13 | 59.67 | 13 of 1494 | 5 | 0 |
| 1 | canvas | 1488 | 20 | 59.40 | 20 of 1486 | 5 | 0 |
| 1 | none | 1497 | 10 | 59.77 | 10 of 1495 | 5 | 0 |
| 2 | painter | 1492 | 15 | 59.57 | 15 of 1490 | 5 | 0 |
| 2 | canvas | 1492 | 15 | 59.57 | 15 of 1490 | 5 | 0 |
| 2 | none | 1506 | 4 | 60.01 | 4 of 1504 | 5 | 0 |
| 3 | painter | 1504 | 4 | 60.02 | 4 of 1502 | 5 | 0 |
| 3 | canvas | 1488 | 19 | 59.38 | 19 of 1486 | 5 | 0 |
| 3 | none | 1489 | 20 | 59.41 | 20 of 1487 | 5 | 258 |
| 4 | painter | 1467 | 41 | 58.52 | 42 of 1465 | 5 | 0 |
| 4 | canvas | 1471 | 36 | 58.73 | 36 of 1469 | 5 | 0 |
| 4 | none | 1478 | 30 | 59.01 | 30 of 1476 | 5 | 244 |
| 5 | painter | 1480 | 29 | 59.02 | 29 of 1478 | 5 | 0 |
| 5 | canvas | 1476 | 31 | 58.92 | 32 of 1474 | 5 | 0 |
| 5 | none | 1496 | 15 | 59.63 | 16 of 1494 | 5 | 0 |
| 6 | painter | 1471 | 41 | 58.58 | 42 of 1469 | 5 | 0 |
| 6 | canvas | 1485 | 26 | 59.15 | 26 of 1483 | 5 | 0 |
| 6 | none | 1472 | 39 | 58.63 | 40 of 1470 | 5 | 0 |
| 7 | painter | 1494 | 15 | 59.59 | 15 of 1492 | 5 | 0 |
| 7 | canvas | 1488 | 21 | 59.33 | 21 of 1486 | 5 | 0 |
| 7 | none | 1495 | 16 | 59.62 | 17 of 1493 | 5 | 263 |
| 8 | painter | 1509 | 0 | 60.18 | 0 of 1507 | 5 | 0 |
| 8 | canvas | 1492 | 17 | 59.54 | 17 of 1490 | 5 | 0 |
| 8 | none | 1489 | 20 | 59.43 | 19 of 1487 | 5 | 0 |
| 9 | painter | 1467 | 41 | 58.53 | 41 of 1465 | 5 | 0 |
| 9 | canvas | 1480 | 33 | 59.05 | 33 of 1478 | 5 | 0 |
| 9 | none | 1476 | 33 | 58.87 | 33 of 1474 | 5 | 239 |
| 10 | painter | 1489 | 19 | 59.43 | 19 of 1487 | 5 | 0 |
| 10 | canvas | 1492 | 18 | 59.54 | 20 of 1490 | 5 | 0 |
| 10 | none | 1493 | 17 | 59.53 | 17 of 1491 | 5 | 257 |
| 11 | painter | 1477 | 31 | 58.96 | 32 of 1475 | 5 | 0 |
| 11 | canvas | 1484 | 24 | 59.23 | 26 of 1482 | 5 | 0 |
| 11 | none | 1475 | 34 | 58.81 | 35 of 1473 | 5 | 208 |
| 12 | painter | 1460 | 47 | 58.31 | 48 of 1458 | 5 | 0 |
| 12 | canvas | 1495 | 13 | 59.65 | 13 of 1493 | 5 | 0 |
| 12 | none | 1478 | 46 | 58.38 | 46 of 1476 | 5 | 232 |

### Refused launches (in no mean)

| launch | GPU | CPU | SUM | composed | missed | composed per second | reason |
| --- | --- | --- | --- | --- | --- | --- | --- |
| none | - | - | - | - | - | - | - |

Largest difference from the independent parser over 36 launches: GPU 0.000000 ms, CPU 0.000000 ms

## Reading these numbers

- The GPU difference is stable: standard deviation 0.004 ms over the rounds. The last session read +0.120 ms, and +0.108 ms without its round 4, which had a 30 Hz launch.
- The CPU difference is not: +0.095 ms here and +0.152 ms in the last session, with a standard deviation of 0.065 ms over these rounds. Round 3 (+0.245 ms) is the largest. It
  is kept, because the rules leave no round out for its value.
- The tables by order are not in the rules. They were added to the script after the untimed launches had started and before any timed value was read. They give the
  same three verdicts for both orders.

## What was done, and the choices the brief left open

- Three untimed launches, then 12 rounds of three launches: painter and Canvas alternating in first place, the floor always last.
- The tool was run unchanged from an export of commit `cfff3303` (`tool/`), because the last session's worktree is gone; no worktree was made. It walks all six entries, so the
  other five were run and their values were not read. Its tables name the commit as "unknown" for that reason.
- No cadence launch and no pictures were made (`RULES.md`, part A, 2 and 4).
- Every value was computed a second time with the independent review's parser (`scripts/review-parse.py`); the largest difference is 0.000000 ms.
- The stop checks for player errors, exceptions and shader or keyword lines ran on every launch and found none.

## Temperature and phone

- Battery 21.4 C before the first launch, 25.3 C at most, 25.2 C at the end; thermal status 0 at the start and end of every launch (`session.log`).
- The phone was left as found: the earlier APK (`c9c187ba...`) installed and its hash checked, rotation settings 0 and 0, awake with the keyguard showing, Wi-Fi off. Different
  now: time, temperature, load, log buffers (the device log was cleared) and the install directory (`phone-as-found.txt`, `phone-as-left.txt`).
- Compositor statistics were disabled by the tool at the end. Whether they were on when the phone was found was not read.
- Not verified: the clocks of the GPU and the CPU, the cause of the 30 Hz state (it did not occur in a timed launch), any other phone.
