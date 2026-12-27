<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI stroke cost

`SwiftUIStrokeCost.swift --measure` prints first-paint processor milliseconds
for the circular outline and for both forms of continuous stroke. Each paint
makes a new hosting controller and reads the layer contents inside the timer.
The columns are shape, width, height, line width, circular `stroke(style:)`,
continuous `stroke(_:style:)`, continuous `stroke(style:)`, and the ratios of
the two continuous costs to the circular cost. Each cost is the minimum of 15
trials with all three forms measured in turn. `--measure-cold` records just the
first trial of each case, before subsequent trials can reuse coverage.

The existing test failed on the full build at `e79e87c955`. For the first
80 × 80 rounded rectangle with a one-point line, the circular outline took
2.78 ms and the two continuous strokes took 14.06 and 15.98 ms. The test
stopped there with a bound of 8.35 ms.

## Item-start build

Ten launches of the full build at `e79e87c955` covered all twelve cases. The
one-minute load at the end of each launch ranged from 60.80 to 90.76 on 32
processors. The table gives the minimum processor milliseconds across those
launches for each form and the ratios of those minima.

| Shape | Size | Line | Circular | Continuous color | Continuous outline | Color / circular | Outline / circular |
|---|---:|---:|---:|---:|---:|---:|---:|
| Rounded rectangle | 80 × 80 | 1 | 1.882 | 8.570 | 10.197 | 4.55× | 5.42× |
| Capsule | 80 × 80 | 1 | 2.070 | 2.540 | 3.844 | 1.23× | 1.86× |
| Rounded rectangle | 80 × 80 | 4 | 1.657 | 9.308 | 10.526 | 5.62× | 6.35× |
| Capsule | 80 × 80 | 4 | 1.837 | 2.556 | 3.792 | 1.39× | 2.06× |
| Rounded rectangle | 80 × 80 | 24 | 1.635 | 13.340 | 14.640 | 8.16× | 8.95× |
| Capsule | 80 × 80 | 24 | 1.902 | 3.348 | 4.506 | 1.76× | 2.37× |
| Rounded rectangle | 360 × 200 | 1 | 4.267 | 90.855 | 90.803 | 21.29× | 21.28× |
| Capsule | 360 × 200 | 1 | 5.619 | 68.911 | 71.040 | 12.26× | 12.64× |
| Rounded rectangle | 360 × 200 | 4 | 4.506 | 84.362 | 88.678 | 18.72× | 19.68× |
| Capsule | 360 × 200 | 4 | 5.086 | 69.984 | 73.110 | 13.76× | 14.37× |
| Rounded rectangle | 360 × 200 | 24 | 5.698 | 81.319 | 80.949 | 14.27× | 14.21× |
| Capsule | 360 × 200 | 24 | 5.094 | 79.849 | 84.925 | 15.68× | 16.67× |

## Circular reference before coverage reuse

The historical full builds use the sources immediately before `a0e054a666`
and at `e89d7e3565`, the first and last product commits of FrameCost. Each
pair ran in turn on the same host, reversing the order of the next pair.
Ten `--measure-cold` launches of each build showed that the circular
outline still takes similar time when first painted. The one-minute load
at the end of a launch was 36.82 to 52.01 on 32 processors. Times are the
minimum processor milliseconds in circular, continuous color and
continuous outline order. Ratios divide each continuous minimum by the
circular minimum of that build.

| Shape | Size | Line | Before times | Before ratios | After times | After ratios |
|---|---:|---:|---:|---:|---:|---:|
| Rounded rectangle | 80 × 80 | 1 | 17.278 / 8.931 / 9.201 | 0.52 / 0.53 | 16.756 / 8.580 / 8.823 | 0.51 / 0.53 |
| Capsule | 80 × 80 | 1 | 12.890 / 4.501 / 5.487 | 0.35 / 0.43 | 11.600 / 4.555 / 5.582 | 0.39 / 0.48 |
| Rounded rectangle | 80 × 80 | 4 | 16.747 / 8.266 / 8.685 | 0.49 / 0.52 | 16.240 / 8.395 / 8.842 | 0.52 / 0.54 |
| Capsule | 80 × 80 | 4 | 13.104 / 3.854 / 4.825 | 0.29 / 0.37 | 12.647 / 4.198 / 5.137 | 0.33 / 0.41 |
| Rounded rectangle | 80 × 80 | 24 | 20.930 / 11.742 / 12.558 | 0.56 / 0.60 | 21.332 / 12.918 / 12.664 | 0.61 / 0.59 |
| Capsule | 80 × 80 | 24 | 16.658 / 5.766 / 6.754 | 0.35 / 0.41 | 17.001 / 6.231 / 7.046 | 0.37 / 0.41 |
| Rounded rectangle | 360 × 200 | 1 | 191.103 / 75.132 / 74.496 | 0.39 / 0.39 | 189.604 / 78.238 / 76.305 | 0.41 / 0.40 |
| Capsule | 360 × 200 | 1 | 52.229 / 53.833 / 53.076 | 1.03 / 1.02 | 53.208 / 55.701 / 55.279 | 1.05 / 1.04 |
| Rounded rectangle | 360 × 200 | 4 | 196.174 / 75.830 / 75.627 | 0.39 / 0.39 | 196.024 / 74.910 / 75.268 | 0.38 / 0.38 |
| Capsule | 360 × 200 | 4 | 60.489 / 53.882 / 54.659 | 0.89 / 0.90 | 61.057 / 54.182 / 56.810 | 0.89 / 0.93 |
| Rounded rectangle | 360 × 200 | 24 | 204.984 / 69.122 / 68.343 | 0.34 / 0.33 | 205.259 / 69.517 / 68.053 | 0.34 / 0.33 |
| Capsule | 360 × 200 | 24 | 78.175 / 67.417 / 68.959 | 0.86 / 0.88 | 78.872 / 66.961 / 67.854 | 0.85 / 0.86 |

The largest median after-to-before change across the ten paired continuous
paints was about 7%. The minimum for the 80 × 80 rounded rectangle with a
24-point color stroke rose by about 10%, while its paired median fell by
about 4%.

## Historical 15-paint measurements

Ten more alternating launches of each historical build used `--measure`.
The one-minute load at the end of a launch was 36.70 to 195.42. Times and
ratios use the same order as the cold table. The last column gives the
median of the after-to-before ratios within matched launches for each
continuous form.

| Shape | Size | Line | Before times | Before ratios | After times | After ratios | Paired continuous change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Rounded rectangle | 80 × 80 | 1 | 16.282 / 7.513 / 8.609 | 0.46 / 0.53 | 1.946 / 7.878 / 9.070 | 4.05 / 4.66 | 0.93 / 0.96 |
| Capsule | 80 × 80 | 1 | 11.620 / 3.984 / 4.986 | 0.34 / 0.43 | 2.061 / 4.051 / 5.104 | 1.97 / 2.48 | 0.98 / 0.97 |
| Rounded rectangle | 80 × 80 | 4 | 16.869 / 7.655 / 8.756 | 0.45 / 0.52 | 1.963 / 8.253 / 9.134 | 4.20 / 4.65 | 0.99 / 0.98 |
| Capsule | 80 × 80 | 4 | 12.854 / 4.131 / 5.118 | 0.32 / 0.40 | 2.118 / 3.989 / 5.210 | 1.88 / 2.46 | 0.97 / 1.02 |
| Rounded rectangle | 80 × 80 | 24 | 21.321 / 11.860 / 12.795 | 0.56 / 0.60 | 2.042 / 12.310 / 13.300 | 6.03 / 6.51 | 1.01 / 0.99 |
| Capsule | 80 × 80 | 24 | 17.114 / 5.938 / 7.028 | 0.35 / 0.41 | 2.313 / 6.437 / 7.313 | 2.78 / 3.16 | 1.00 / 1.01 |
| Rounded rectangle | 360 × 200 | 1 | 201.459 / 79.363 / 78.776 | 0.39 / 0.39 | 4.035 / 79.428 / 78.303 | 19.68 / 19.40 | 1.00 / 0.99 |
| Capsule | 360 × 200 | 1 | 53.188 / 57.758 / 57.043 | 1.09 / 1.07 | 5.307 / 54.629 / 56.614 | 10.29 / 10.67 | 0.99 / 0.99 |
| Rounded rectangle | 360 × 200 | 4 | 207.066 / 76.407 / 76.676 | 0.37 / 0.37 | 4.309 / 76.403 / 76.478 | 17.73 / 17.75 | 0.99 / 1.00 |
| Capsule | 360 × 200 | 4 | 58.379 / 55.154 / 56.216 | 0.94 / 0.96 | 5.638 / 56.242 / 57.416 | 9.98 / 10.18 | 1.01 / 0.98 |
| Rounded rectangle | 360 × 200 | 24 | 206.287 / 67.753 / 69.709 | 0.33 / 0.34 | 4.801 / 67.944 / 68.940 | 14.15 / 14.36 | 0.99 / 0.99 |
| Capsule | 360 × 200 | 24 | 75.832 / 66.906 / 66.141 | 0.88 / 0.87 | 4.901 / 71.426 / 72.940 | 14.57 / 14.88 | 1.03 / 0.99 |

With coverage reuse, the circular minima fell by 82% to 98%. The largest
increase in the matched continuous ratios was about 3%. The separate minima
for the 360 × 200 capsule with a 24-point continuous outline were 66.141
and 72.940 ms, a 10.3% difference. Its matched ratio was 0.99 and its
cold minimum fell from 68.959 to 67.854 ms. The timings do not identify
an intrinsic continuous-paint slowdown above 10%.

For each case, dividing three times the old circular minimum by the new
cold circular minimum gives the largest multiplier that preserves the old
budget. The smallest is 2.87, for the 360 × 200 capsule with a four-point
line. The check uses 1.4, which stays below that budget for every case.

## Regression check

The test launches five processes and measures each circular outline before
its coverage has been cached by another trial. Each continuous stroke is
measured alongside that paint. The median of the five paired ratios is
checked against 1.4 separately for every shape, size, line width and stroke
form. The test also checks the reuse of the unchanged color and gradient pictures
and reads the changed gradient's pixels.

On the item-start build, all 20 trials without added load passed. Their
largest median was 1.119×. The one-minute load at the end of the trials was
37.63 to 112.65 on 32 processors. All 20 trials with a busy process pinned
to each processor also passed. Their largest median was 1.076×, and the
one-minute load at the end of the trials was 51.40 to 293.99.

With the continuous-corner paint from
`b51a086f86` disabled in a scratch build, the test rejected medians of
25.71× without added load and 25.84× with one busy process pinned to each
processor. The same executable loaded the replacement SwiftUI library for
those two trials.

The named `make test` on the full build passed in 187 seconds of elapsed
time for the test during the loaded trials.
