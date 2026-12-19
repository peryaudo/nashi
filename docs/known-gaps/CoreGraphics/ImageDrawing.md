<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/ImageDrawing

- 2026-12-19 (spec): the pages say nothing of the filters behind `CGInterpolationQuality.default`,
  `low`, `medium` and `high`, and this area probes scaled drawing without interpolation only. A
  scaled image under another quality, with `shouldInterpolate` true, is unspecified until probes
  record it.
- 2026-12-19 (spec): edges of drawn images, fractional scale factors, and images whose color space is of
  another model than the context's are neither documented nor probed (the memo, "Not probed").
