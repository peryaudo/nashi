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
at the end of a launch was 36.82 to 52.01 on 32 processors. The smallest
processor milliseconds by case were as follows.

| Shape | Size | Line | Before | After |
|---|---:|---:|---:|---:|
| Rounded rectangle | 80 × 80 | 1 | 17.278 | 16.756 |
| Capsule | 80 × 80 | 1 | 12.890 | 11.600 |
| Rounded rectangle | 80 × 80 | 4 | 16.747 | 16.240 |
| Capsule | 80 × 80 | 4 | 13.104 | 12.647 |
| Rounded rectangle | 80 × 80 | 24 | 20.930 | 21.332 |
| Capsule | 80 × 80 | 24 | 16.658 | 17.001 |
| Rounded rectangle | 360 × 200 | 1 | 191.103 | 189.604 |
| Capsule | 360 × 200 | 1 | 52.229 | 53.208 |
| Rounded rectangle | 360 × 200 | 4 | 196.174 | 196.024 |
| Capsule | 360 × 200 | 4 | 60.489 | 61.057 |
| Rounded rectangle | 360 × 200 | 24 | 204.984 | 205.259 |
| Capsule | 360 × 200 | 24 | 78.175 | 78.872 |

## Regression check

The test launches five processes and measures each circular outline before
its coverage has been cached by another trial. Each continuous stroke is
measured alongside that paint. The median of the five paired ratios is
checked against 1.4 separately for every shape, size, line width and stroke form. The
test also checks the reuse of the unchanged color and gradient pictures
and reads the changed gradient's pixels.

On the item-start build, all 20 trials without added load passed. Their
largest median was 1.119×. The one-minute load at the end of the trials was
37.63 to 112.65 on 32 processors. With the continuous-corner paint from
`b51a086f86` disabled in a scratch build, the test rejected medians of
25.71× without added load and 25.84× with one busy process pinned to each
processor. The same executable loaded the replacement SwiftUI library for
those two trials.
