## GPU time (`gpuFrameTime`), ms

| scene | state | renderer | r1 | r2 | r3 | mean | windows counted | unread % | dumps |
|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | painter | 11.100 | 11.074 | 11.104 | 11.093 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-painter/` |
| surfaces | rest | canvas | 2.176 | 2.190 | 2.182 | 2.183 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-canvas/` |
| surfaces | rest | none | 0.688 | 0.690 | 0.688 | 0.689 | 5/5/5 | 0.6 / 0.3 / 0.3 | `r{1,2,3}/rest-none/` |
| surfaces | transition | painter | 10.922 | 10.916 | 10.912 | 10.917 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-painter/` |
| surfaces | transition | canvas | 2.168 | 2.164 | 2.158 | 2.163 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-canvas/` |
| surfaces | transition | none | 0.688 | 0.692 | 0.690 | 0.690 | 5/5/5 | 0.8 / 0.4 / 0.9 | `r{1,2,3}/transition-none/` |
| typography | rest | painter | 7.480 | 7.482 | 7.454 | 7.472 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-painter/` |
| typography | rest | canvas | 1.630 | 1.630 | 1.610 | 1.623 | 5/5/5 | 3.3 / 5.5 / 3.5 | `r{1,2,3}/rest-canvas/` |
| typography | rest | none | 0.690 | 0.690 | 0.690 | 0.690 | 5/5/5 | 1.2 / 0.8 / 0.7 | `r{1,2,3}/rest-none/` |
| typography | transition | painter | 7.522 | 7.520 | 7.494 | 7.512 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-painter/` |
| typography | transition | canvas | 1.660 | 1.662 | 1.632 | 1.651 | 5/5/5 | 8.9 / 13.3 / 15.9 | `r{1,2,3}/transition-canvas/` |
| typography | transition | none | 0.690 | 0.692 | 0.690 | 0.691 | 5/5/5 | 0.5 / 0.2 / 0.4 | `r{1,2,3}/transition-none/` |
| layout | rest | painter | 6.900 | 6.900 | 6.900 | 6.900 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-painter/` |
| layout | rest | canvas | 2.174 | 2.176 | 2.182 | 2.177 | 5/5/5 | 2.1 / 2.9 / 2.1 | `r{1,2,3}/rest-canvas/` |
| layout | rest | none | 0.688 | 0.690 | 0.690 | 0.689 | 5/5/5 | 0.8 / 0.6 / 0.5 | `r{1,2,3}/rest-none/` |
| layout | transition | painter | 6.852 | 6.854 | 6.850 | 6.852 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-painter/` |
| layout | transition | canvas | 2.186 | 2.184 | 2.188 | 2.186 | 5/5/5 | 5.5 / 5.2 / 11.3 | `r{1,2,3}/transition-canvas/` |
| layout | transition | none | 0.690 | 0.690 | 0.692 | 0.691 | 5/5/5 | 0.8 / 0.4 / 0.8 | `r{1,2,3}/transition-none/` |

## Compositor, 10 s window: panel-rate test and `frameReady` cadence

| scene | state | renderer | averageFPS | dropped | >17 ms / intervals (histogram) | >17.0 ms / intervals (`--latency`) | latency rows | frameReady mean ms | met | dumps |
|---|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | painter | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 607 | 0 of 125 / 1 of 126 / 0 of 125 | 126 / 127 / 126 | 16.80 / 16.64 / 16.68 | yes / yes / yes | `c{1,2,3}/rest/surfaces-painter/` |
| surfaces | rest | canvas | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.67 / 16.66 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/surfaces-canvas/` |
| surfaces | rest | none | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 126 / 0 of 125 | 127 / 127 / 126 | 16.66 / 16.66 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/surfaces-none/` |
| surfaces | transition | painter | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.80 / 16.64 / 16.68 | yes / yes / yes | `c{1,2,3}/transition/surfaces-painter/` |
| surfaces | transition | canvas | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 601 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 126 | 126 / 126 / 127 | 16.66 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/surfaces-canvas/` |
| surfaces | transition | none | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/surfaces-none/` |
| typography | rest | painter | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 603 / 0 of 603 | 0 of 126 / 0 of 126 / 0 of 126 | 127 / 127 / 127 | 16.65 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/typography-painter/` |
| typography | rest | canvas | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.66 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/typography-canvas/` |
| typography | rest | none | 62.50 / 62.50 / 62.49 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/typography-none/` |
| typography | transition | painter | 62.50 / 62.49 / 62.49 | 0 / 0 / 0 | 0 of 602 / 0 of 601 / 0 of 601 | 0 of 125 / 1 of 125 / 0 of 126 | 126 / 126 / 127 | 16.65 / 16.64 / 16.80 | yes / yes / yes | `c{1,2,3}/transition/typography-painter/` |
| typography | transition | canvas | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 125 / 0 of 125 | 127 / 126 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/typography-canvas/` |
| typography | transition | none | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 125 / 1 of 126 | 127 / 126 / 127 | 16.67 / 16.67 / 16.64 | yes / yes / yes | `c{1,2,3}/transition/typography-none/` |
| layout | rest | painter | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 126 / 0 of 125 | 127 / 127 / 126 | 16.67 / 16.83 / 16.82 | yes / yes / yes | `c{1,2,3}/rest/layout-painter/` |
| layout | rest | canvas | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.66 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/layout-canvas/` |
| layout | rest | none | 62.49 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 601 / 0 of 601 | 0 of 125 / 0 of 126 / 0 of 125 | 126 / 127 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/layout-none/` |
| layout | transition | painter | 62.49 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.82 / 16.81 / 16.81 | yes / yes / yes | `c{1,2,3}/transition/layout-painter/` |
| layout | transition | canvas | 62.50 / 62.50 / 62.49 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/layout-canvas/` |
| layout | transition | none | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 126 / 1 of 125 | 127 / 127 / 126 | 16.67 / 16.67 / 16.81 | yes / yes / yes | `c{1,2,3}/transition/layout-none/` |

## Process CPU per presented frame, ms

| scene | state | renderer | r1 | r2 | r3 | mean | spread | cpu % of one core | presented / dropped | drawn (player) |
|---|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | painter | 6.28 | 6.16 | 6.18 | 6.21 | 0.12 | 38 / 37 / 37 | 1505/0, 1505/0, 1507/0 | 0 / 0 / 0 |
| surfaces | rest | canvas | 7.08 | 7.19 | 7.21 | 7.16 | 0.13 | 43 / 43 / 43 | 1505/0, 1506/0, 1512/0 | 0 / 0 / 0 |
| surfaces | rest | none | 6.51 | 6.46 | 6.44 | 6.47 | 0.07 | 39 / 39 / 39 | 1507/0, 1508/0, 1506/0 | 0 / 0 / 0 |
| surfaces | transition | painter | 6.71 | 6.80 | 6.78 | 6.76 | 0.09 | 40 / 41 / 41 | 1506/0, 1507/0, 1506/0 | 1440 / 1440 / 1440 |
| surfaces | transition | canvas | 8.52 | 8.46 | 8.53 | 8.50 | 0.07 | 51 / 51 / 51 | 1507/0, 1507/0, 1508/0 | 1440 / 1440 / 1440 |
| surfaces | transition | none | 6.46 | 6.50 | 6.44 | 6.47 | 0.06 | 39 / 39 / 39 | 1508/0, 1506/0, 1504/0 | 0 / 0 / 0 |
| typography | rest | painter | 6.99 | 7.08 | 6.98 | 7.02 | 0.10 | 42 / 43 / 42 | 1507/0, 1510/0, 1509/0 | 0 / 0 / 0 |
| typography | rest | canvas | 7.12 | 7.01 | 7.07 | 7.07 | 0.11 | 43 / 42 / 43 | 1508/0, 1508/0, 1510/0 | 0 / 0 / 0 |
| typography | rest | none | 6.30 | 6.67 | 6.34 | 6.44 | 0.37 | 38 / 38 / 38 | 1510/0, 1443/0, 1509/0 | 0 / 0 / 0 |
| typography | transition | painter | 7.72 | 7.75 | 7.66 | 7.71 | 0.09 | 46 / 47 / 46 | 1507/0, 1507/0, 1513/0 | 1440 / 1440 / 1440 |
| typography | transition | canvas | 8.32 | 8.22 | 7.98 | 8.17 | 0.34 | 50 / 50 / 48 | 1508/0, 1509/0, 1506/0 | 1440 / 1440 / 1440 |
| typography | transition | none | 6.33 | 6.41 | 6.37 | 6.37 | 0.08 | 38 / 39 / 38 | 1511/0, 1510/0, 1509/0 | 0 / 0 / 0 |
| layout | rest | painter | 6.82 | 6.84 | 6.82 | 6.83 | 0.02 | 41 / 41 / 41 | 1507/0, 1508/0, 1507/0 | 0 / 0 / 0 |
| layout | rest | canvas | 6.68 | 6.75 | 6.79 | 6.74 | 0.11 | 40 / 41 / 41 | 1510/0, 1508/0, 1510/0 | 0 / 0 / 0 |
| layout | rest | none | 6.36 | 6.39 | 6.32 | 6.36 | 0.07 | 38 / 38 / 38 | 1511/0, 1511/0, 1511/0 | 0 / 0 / 0 |
| layout | transition | painter | 7.32 | 7.37 | 7.29 | 7.33 | 0.08 | 44 / 44 / 44 | 1508/0, 1508/0, 1509/0 | 1440 / 1440 / 1440 |
| layout | transition | canvas | 7.92 | 7.88 | 7.78 | 7.86 | 0.14 | 48 / 48 / 47 | 1510/0, 1511/0, 1509/0 | 1440 / 1440 / 1440 |
| layout | transition | none | 6.38 | 6.37 | 6.34 | 6.36 | 0.04 | 38 / 38 / 38 | 1510/0, 1508/0, 1510/0 | 0 / 0 / 0 |

## Main-thread time in transition (wall, `unity-threads.md`), ms, first window left out

| scene | renderer | mean per round | p50 | p95 | max |
|---|---|---|---|---|---|
| surfaces | painter | 16.65 / 16.65 / 16.66 | 16.65 / 16.66 / 16.64 | 17.37 / 17.35 / 17.38 | 18.14 / 18.32 / 18.77 |
| surfaces | canvas | 16.65 / 16.65 / 16.65 | 16.66 / 16.70 / 16.69 | 17.34 / 17.61 / 17.68 | 18.46 / 18.73 / 18.29 |
| typography | painter | 16.65 / 16.65 / 16.65 | 16.66 / 16.66 / 16.66 | 17.25 / 17.19 / 17.19 | 18.92 / 19.34 / 18.36 |
| typography | canvas | 16.65 / 16.65 / 16.65 | 16.64 / 16.65 / 16.64 | 17.21 / 17.16 / 17.26 | 18.13 / 18.09 / 18.03 |
| layout | painter | 16.65 / 16.65 / 16.65 | 16.66 / 16.65 / 16.66 | 17.20 / 17.13 / 17.16 | 18.30 / 18.44 / 18.48 |
| layout | canvas | 16.65 / 16.65 / 16.65 | 16.65 / 16.66 / 16.66 | 17.20 / 17.23 / 17.22 | 17.70 / 18.13 / 18.04 |

## Verdicts

| scene | state | GPU instrument | painter | Canvas | difference | band | GPU | CPU painter | CPU Canvas | difference | CPU per frame |
|---|---|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | gpuFrameTime | 11.093 | 2.183 | +8.910 | 0.030 | FAIL | 6.21 | 7.16 | -0.95 | lower |
| surfaces | transition | gpuFrameTime | 10.917 | 2.163 | +8.753 | 0.010 | FAIL | 6.76 | 8.50 | -1.74 | lower |
| typography | rest | gpuFrameTime | 7.472 | 1.623 | +5.849 | 0.028 | FAIL | 7.02 | 7.07 | -0.05 | lower |
| typography | transition | gpuFrameTime | 7.512 | 1.651 | +5.861 | 0.030 | FAIL | 7.71 | 8.17 | -0.46 | lower |
| layout | rest | gpuFrameTime | 6.900 | 2.177 | +4.723 | 0.008 | FAIL | 6.83 | 6.74 | +0.09 | NOT lower |
| layout | transition | gpuFrameTime | 6.852 | 2.186 | +4.666 | 0.004 | FAIL | 7.33 | 7.86 | -0.53 | lower |

Counts: {'GPU': {'FAIL': 6}, 'CPU': {'lower': 5, 'NOT lower': 1}}
