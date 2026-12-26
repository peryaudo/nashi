<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewBlur

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewBlur.md).

## Differences in single pixels

PROMPT.md §7.6, "Single pixels in a line of an app". The nine pixel profiles of `SwiftUI/EnvironmentTraits` stay failing; the values are in
[that area's gaps file](EnvironmentTraits.md#oracle-comparison).

## Not covered

- An effect other than a blur, or a `blur` under one, around a navigation or tab view that stays in the hosting view: the effect traps with its name.
- A view that stays in the hosting view is blurred apart from what is drawn beside it under the same blur.
- Under a rotation or a scale with unequal factors, the deviation is taken along the picture's axes.
- A material under a blur sees only what is inside the blur.
- What the oracle was not yet asked is under "Not probed" in the memo.
