<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerContents

- 2026-12-21, on the Nashi target: 167 of the 169 public probes pass. Both that differ set a center
  rectangle 0.005 wide (a degenerate extent) and sample with `.default` interpolation; their
  `.none` counterparts pass. Only pixels at the ends of the stretched part differ, and the two axes
  of one recording do not agree on where that part begins, so no rule is fitted.

  | Probe | Record, pixel, channel | Oracle | Target |
  |---|---|---|---|
  | `nine_parts_pixel_tiny_boundary_default` | vertical, 64, green | 0.462745 | 0.313725 |
  | `nine_parts_pixel_tiny_pixel_center_default` | horizontal, 80, red | 0.564706 | 0.580392 |
  | `nine_parts_pixel_tiny_pixel_center_default` | vertical, 16, green | 0.313725 | 0.349020 |

- These trap with `nashiUnimplemented`, for lack of an observation: `display()` on a layer of class
  `CALayer` itself (other than an image view's) or of a subclass whose `draw(in:)` reaches the base
  one and draws nothing, `display()` on flipped geometry or below it, a backing store whose size is not a whole number of
  pixels or empty, scaled layer images at interpolation `.low` or `.medium`, reduced ones at `.none`,
  unequal fixed parts of a center rectangle that do not fit, `render(in:)` below flipped geometry, a border together with a corner
  radius, `convert(_:to:)` and `convert(_:from:)` across flipped geometry, a center rectangle with a
  negative extent, a crop or center on an image view with a template, orientation or caps, and
  `UIView.isOpaque` on a subclass other than `UIImageView`.
- A plain view and its layer start opaque. On a custom subclass of `UIView` the target still leaves
  the layer's `isOpaque` false; the oracle records view and layer both opaque on a subclass that
  overrides `draw(_:)` (`UIKit/DrawRect` `defaults_subclass`), which that area's item has to give.

- `CALayerContentsFormat`, the type of `CALayer.contentsFormat`, has no `api-docs` entry yet. Its page
  (https://developer.apple.com/documentation/quartzcore/calayercontentsformat) lists `init(rawValue:)`,
  `RGBA8Uint`, `RGBA16Float`, `gray8Uint` and `automatic`. It chooses the storage that a layer makes for its own
  drawing, which is outside the goal of this area.
