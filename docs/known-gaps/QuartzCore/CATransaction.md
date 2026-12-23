<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CATransaction

`make conform FILTER=QuartzCore/CATransaction` reported public 40/40 PASS.

- `CAMediaTimingFunction.init(coder:)` and `encode(with:)` are unimplemented; no probe archives one.
- `setValue(_:forKey:)` of the completion block key traps.
- `CALayer.layoutIfNeeded()` and `needsLayout()` remain unimplemented.
- What the memo lists under "Not probed" ([CATransaction](../../spec/QuartzCore/CATransaction.md)).
