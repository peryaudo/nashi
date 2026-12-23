# UIColor known gaps

After adopting the documented trait inventory and implementing the semantic palette, the target judge reports
211/223 public probes passing, with the same twelve failures. All thirteen new
style, palette and resolution probes pass, including nested resolution.

The oracle and target values for the following unchanged public probes are
recorded in the [UIColor section of the known-gaps document](../../known-gaps.md#uikituicolor).

- `reflect_UIColor` waits for Objective-C class reflection.
- `default_initializer` waits for class-cluster allocation identity.
- `cgcolor_getRed`, `cgcolor_getHue`, `fixed_getWhite`, `getWhite_rgb`,
  `conversion_device_rgb_getRed`, `conversion_extended_srgb_getRed`,
  `conversion_generic_rgb_getRed`, `conversion_device_rgb_getWhite`,
  `conversion_extended_srgb_getWhite`, and `conversion_generic_rgb_getWhite`
  wait for exact CoreGraphics color-space conversion arithmetic.

Successful named-color lookup remains unverified against the oracle, as
recorded in `docs/known-gaps/nashi/Resources.md`.

`cgColor` and `getRed` of a dynamic color use `UITraitCollection.current`; the other operations that
depend on it, palette variations for a changed app tint, and the variations for accessibility contrast
and interface level beyond those of docs/spec/UIKit/UITraitCollection.md (U10), remain unobserved.

The E1–E10 dynamic equality probes all pass. The latest judge run reports
221/233, with the twelve existing failures listed above. The equality rule and
the oracle observations are recorded in the [UIColor spec memo](../../spec/UIKit/UIColor.md).
