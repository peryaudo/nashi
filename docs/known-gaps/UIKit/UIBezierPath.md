<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIBezierPath

- 2026-12-18 (spec) The initializers `init(CGPath:)`
  (https://developer.apple.com/documentation/uikit/uibezierpath/init(cgpath:)-7bop1) and
  `init(ovalInRect:)`
  (https://developer.apple.com/documentation/uikit/uibezierpath/init(ovalinrect:)) have a page with a
  declaration and no text. They are second spellings of `init(cgPath:)` and `init(ovalIn:)`, which
  have full pages. Neither has an `api-docs` entry; a target app that calls one is the reason to add it.
