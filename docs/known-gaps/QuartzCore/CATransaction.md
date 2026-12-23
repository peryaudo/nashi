<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CATransaction

`make conform FILTER=QuartzCore/CATransaction` reported public 40/40 PASS.

- `CAMediaTimingFunction.init(coder:)` and `encode(with:)` are unimplemented; no probe archives one.
- `CALayer.layoutIfNeeded()`, and `needsLayout()` of a view's layer, remain unimplemented.
- `setValue(_:forKey:)` of the completion block key waits for an oracle answer on what setting it does.
- What the memo lists under "Not probed" ([CATransaction](../../spec/QuartzCore/CATransaction.md)).
