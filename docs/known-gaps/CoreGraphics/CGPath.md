<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGPath

- 2026-12-19 (spec) `CGPath.typeID` (https://developer.apple.com/documentation/coregraphics/cgpath/typeid) has an `api-docs` entry and a compile probe (`docs/spec/CoreGraphics/CGPathInventory.md`) but is not declared in Nashi yet; its type `CFTypeID` has its entry in `api-docs/ImageIO.json`. The number it returns is not probed.
- 2026-12-18 (spec) The C functions that build and query paths (`CGPathAddArc`, `CGPathContainsPoint`, `CGPathEqualToPath` and the like) have no `api-docs` entry: their pages show an Objective-C declaration only, and the members of `CGPath` and `CGMutablePath` cover what they do (`docs/spec/CoreGraphics/CGPath.md`, "Scope").

- `arc_radius_nan`, `arc_radius_infinite`, `relative_radius_nan`, and
  `relative_radius_infinite`: non-finite radii retain the recorded NaN elements, but the control
  and path box sizes and origins still differ. These are permitted non-finite gaps in this item.
  They are the only public probes of the area that fail on the target.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/BitmapContext.swift`:1586: `CGPath.boundingBox` after `CGMutablePath.addPath(_:transform:)` adds, to an empty path, a path holding one full circle made by `addArc` from 0 to 2π under a shear, with a scaling, rotating or shearing transform, is not verified.
