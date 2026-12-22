<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGPathInventory

## Linux baseline

`make conform FILTER=CoreGraphics/CGPathInventory` exited 2 and reported
`public 0/1 PASS (1 FAIL)` with zero TRAP.

- `CoreGraphics/CGPathInventory/compile_CGPath_typeID` — FAIL (`build_error`,
  `no such module 'CoreGraphics'`). The probe awaits the target declarations
  of `CGPath.typeID` and `CFTypeID`. It remains enabled.
  `CoreGraphics/CGPathOnTarget` implements the value side only: the probe
  imports `CoreFoundation`, a module the target lacks.
