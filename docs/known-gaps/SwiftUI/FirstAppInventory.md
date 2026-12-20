<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FirstAppInventory

The area is registered in `conformance/TARGET_AREAS.txt`. The target build succeeds,
and `make conform FILTER=SwiftUI/FirstAppInventory` reports 414/418 PASS (4 FAIL),
judged against the Nashi target. The four public probes remain unmodified and
unskipped.

- `compile_ownership_member_Image_init_uiImage` waits for UIKit's `UIImage`.
- `compile_ownership_member_StrokeStyle_init_lineWidth` and
  `compile_ownership_member_stroke` wait for CoreGraphics' `CGLineCap` and
  `CGLineJoin`, both named by the documented initializer signature.
- `compile_ownership_member_modelContainer` waits for SwiftData's `ModelContainer`
  and the SwiftUI build dependency that will make that type available.

The target lacks these signature types. Their dependent SwiftUI members remain
undeclared until the corresponding areas supply them.

## Body metatype witnesses

The additional public witnesses `compile_EmptyView_Body` and `compile_Never_Body`
both have oracle goldens recording `compiles: true`. Their earlier individual
host runs each reported 0 PASS and 1 FAIL at `import SwiftUI`. The target
integration test passed with both metatypes. The combined area's target-stage
verdict including these two witnesses remains to be verified.
