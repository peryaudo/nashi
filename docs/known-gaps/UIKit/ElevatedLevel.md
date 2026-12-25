<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/ElevatedLevel

## Not covered

- `UITraitOverrides` declares `userInterfaceLevel` only; its other traits, its subscripts, `contains(_:)` and
  `remove(_:)` are not declared.
- `fullScreenCover(item:onDismiss:content:)` is not declared; `SwiftUI/Covers` takes it. The dismissal and
  callbacks of a cover are not checked by this area.
- A `UILabel` an app makes draws no text, in a sheet or elsewhere: the gap is that of the label, not of the level.
- A review finding that names a holdout probe is open, not verified against the oracle: The levels that a child of a navigation controller presented as a page sheet reads in `viewDidLoad` and `viewWillAppear`, from its own traits and from `UITraitCollection.current`.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AssetImages.swift`:124: For `Image(uiImage:)` of an image whose tint is a system background color, shown in a sheet in the dark style: which components the tint is drawn with (the target uses those of the base level).
- Open, not verified against the oracle: the frames, converted to the window, of the lower sheets under another page
  sheet. No rule is established. A recording of every sheet's frame with two and with four page sheets up
  (presented unanimated, from the root) would settle it; the probe set is closed, so none is asked for.
- Open, not verified against the oracle: SwiftUI content of `.sheet(isPresented:)` in landscape, dark style. The
  target gives the elevated level, as `sheet_in_landscape` records for a UIKit page sheet only. A recording after a
  turn to landscape of the content's `userInterfaceLevel` and of a picture of a `List` in the sheet (ground color at
  the left and right edges, a row's color) would settle it; the probe set is closed, so none is asked for.

## Public probes left failing

- `containers_in_sheet` waits for `UITabBarController`.
- `moved_and_reused_after_sheet` waits for `UITraitUserInterfaceLevel` and `UIView.registerForTraitChanges`
  (`UIKit/UITraitCollection`).
- `representable_in_swiftui_presented` waits for `UIViewRepresentable` and `UIViewControllerRepresentable`.
- `swiftui_styles_presented` waits for `ShapeStyle.background`.
- `third_sheet_and_sheet_over_cover`: with three sheets the oracle draws the two lower ones 370 points wide,
  from 72 and 62; the target leaves them at their own frames (402 wide, from 62 and 72). One recording of three
  sheets gives no rule: the lower sheet's frame with two and with four would settle it. Over a full-screen cover
  the oracle records (0.078431, 0.098039, 0.070588) inside the sheet and (0.043137, 0.058824, 0.035294) above
  it, where the target gives the sheet's elevated background; no rule found explains these.

Probes that draw a full window more than once run past the time limit in a Work step's unoptimized build
(`harness/build-kinds.md`) and pass in the full build.

- Review finding open, not verified against the oracle: `Sources/UIKit/UIViewController.swift`:294: The dimming of a page sheet presented from a current-context controller that was itself presented from a sheet.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIViewController.swift`:293: The frame of a currentContext or overCurrentContext presentation made from a sheet resting at a medium or height detent.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/CanvasDrawing.swift`:693: The level used when a Canvas draws, or a SwiftUI image is resampled from, an image with a dynamic system background tint inside a sheet in the dark style.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIViewController.swift`:236: The interface level of a controller whose sheet presentation is abandoned before it takes place, for example because the window's root is replaced.
