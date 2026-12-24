<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/ElevatedLevel

## Probes left failing

- `override_base_on_presented`, `override_elevated_on_root`, `override_elevated_on_window`: they write a level
  with `traitOverrides`, whose type `UITraitOverrides` belongs to another area and is not declared
  (`docs/known-gaps/UIKit/UIView.md`). What they record is in U5 of `docs/spec/UIKit/ElevatedLevel.md`.

## Not covered

- `currentContext` and `overCurrentContext` from a presented controller trap; only the window's root presents them.
- `fullScreenCover(item:onDismiss:content:)` is not declared; `SwiftUI/Covers` takes it, with dismissal and the
  callbacks of a cover, which this area does not check.
- A `UILabel` an app makes draws no text, in a sheet or elsewhere: the gap is that of the label, not of the level.
- A third sheet, a sheet over a full-screen cover and the lower sheet under another are not recorded
  (`docs/spec/UIKit/ElevatedLevel.md`, "Not probed").
- A review finding that names a holdout probe is open, not verified against the oracle: The levels that a child of a navigation controller presented as a page sheet reads in `viewDidLoad` and `viewWillAppear`, from its own traits and from `UITraitCollection.current`.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/ElevatedLevel.md`:62: For `present(_:animated:completion:)` from the window's root with `currentContext` or `overCurrentContext`: whether the presenter's view stays in the window, and which appearance callbacks the presenter gets on presentation and dismissal.
