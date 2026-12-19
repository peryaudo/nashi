<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGPath

- 2026-12-18 (spec) `CGPath.typeID` (https://developer.apple.com/documentation/coregraphics/cgpath/typeid) is not declared and has no `api-docs` entry, like `CGColor.typeID` and `CGColorSpace.typeID`: it returns a Core Foundation type identifier, which says nothing about a path as a value.
- 2026-12-18 (spec) The C functions that build and query paths (`CGPathAddArc`, `CGPathContainsPoint`, `CGPathEqualToPath` and the like) have no `api-docs` entry: their pages show an Objective-C declaration only, and the members of `CGPath` and `CGMutablePath` cover what they do (`docs/spec/CoreGraphics/CGPath.md`, "Scope").
