<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/PathDerived

- 2026-12-19 (spec) The C functions that derive a path (`CGPathCreateCopyByStrokingPath`, `CGPathCreateCopyByDashingPath`, `CGPathCreateCopyByUnioningPath`, `CGPathIntersectsPath` and the others cited in `docs/spec/CoreGraphics/PathDerived.md`, "Sources") have no `api-docs` entry: their pages show an Objective-C declaration only, and the thirteen members of `CGPath` cover what they do.
