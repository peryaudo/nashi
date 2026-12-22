<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIBezierPath

- 2026-12-19 (spec) The oracle's compiler rejected `init(CGPath:)` and `init(ovalInRect:)`
  as obsoleted in Swift 3, renamed to `init(cgPath:)` and `init(ovalIn:)` respectively
  (commit `9f5cb0637d`, `docs/spec/UIKit/UIBezierPath.md`, "Scope"). Both documented spellings
  have unavailable inventory entries. The two selector compile probes now compile the renamed
  spellings.

## On the Nashi target (2026-12-22)

`make conform FILTER=UIKit/UIBezierPath` printed `UIKit/UIBezierPath: public 337/337 PASS`.

`init(coder:)`, `encode(with:)` and `supportsSecureCoding` are `nashiUnimplemented`, as are
`setLineDash` with a negative count or a nil pattern with a positive count.
