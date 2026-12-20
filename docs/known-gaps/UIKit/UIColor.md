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

Dynamic color operations that depend on the current trait environment,
and palette variations for accessibility contrast, interface level and a changed
app tint, remain unobserved. See the UIColor spec memo.

Equality where one or both colors are dynamic (`isEqual(_:)`, `==`, `hash`) has
no oracle golden yet; the open points E1–E10 are listed under "Equality of
dynamic colors" in the [UIColor spec memo](../../spec/UIKit/UIColor.md).

The E1–E10 dynamic equality probes have been authored. Their oracle answers and target verification are pending; the behavior of dynamic equality is still open until those answers establish the rule.
