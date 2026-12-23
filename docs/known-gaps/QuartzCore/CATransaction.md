<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CATransaction

`make conform FILTER=QuartzCore/CATransaction` reported public 40/40 PASS.

- `CAMediaTimingFunction.init(coder:)` and `encode(with:)` are unimplemented; no probe archives one.
- `CALayer.layoutIfNeeded()` remains unimplemented.
- What the memo lists under "Not probed" ([CATransaction](../../spec/QuartzCore/CATransaction.md)).

## Open, not verified against the oracle

- The most layout repeats within one flush. The goldens go as far as ten marks, giving 11 calls
  (`QuartzCore/CALayer/layout_marking_itself_ten_times`, `view_layout_marking_view_ten_times`). The target
  stops after 100 repeats; no golden gives the number. Inputs: a `layoutSubviews()` and a standalone
  `layoutSublayers()` that call `setNeedsLayout()` on their first 1000 calls, with the call count and
  `needsLayout()` after each of two flushes.
- A view's `layoutSubviews()` that, on its first call, calls `addSubview` with an existing or a new child,
  `insertSubview`, `bringSubviewToFront`, `sendSubviewToBack`, `exchangeSubview` or a child's
  `removeFromSuperview()`. The target does not mark the view again. The only golden near these adds and removes
  a plain sublayer, with one layout call (`QuartzCore/CALayer/view_layout_adding_sublayer_repeat`). Inputs: one
  of the calls, then the layout count and `view.layer.needsLayout()` after a flush.
