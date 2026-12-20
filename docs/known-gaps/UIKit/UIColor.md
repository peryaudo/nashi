# UIColor known gaps

After implementing explicit dynamic-provider resolution, the target judge reports
198/210 public probes passing, with the same twelve failures.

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

Semantic system color properties still await oracle component observations for
light and dark traits. The public compile probes for these properties, dynamic
initialization and explicit resolution pass, but record no runtime behavior.
The trait style initializer and property are also absent from the API inventory.
