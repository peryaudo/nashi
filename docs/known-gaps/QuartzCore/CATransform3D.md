<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: QuartzCore/CATransform3D

None of the following is declared or has an `api-docs` entry (`docs/spec/QuartzCore/CATransform3D.md`, "Scope").

- 2026-12-18 (spec) `CATransform3D.init(_:)` from a `float4x4` and from a `double4x4`
  (https://developer.apple.com/documentation/quartzcore/catransform3d/init(_:)-6awvy and
  https://developer.apple.com/documentation/quartzcore/catransform3d/init(_:)-6euzs). Their parameter
  types belong to `simd`, which no module of Nashi declares. The pages name macOS alone, without a version.
- 2026-12-18 (spec) `NSValue.init(caTransform3D:)` and `NSValue.caTransform3DValue`, listed on
  https://developer.apple.com/documentation/foundation/nsvalue, and the bridge between `CATransform3D`
  and `NSValue` that Apple's Swift overlay generates
  (https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/QuartzCore/NSValue.swift.gyb).
  The item covers the matrix and its functions only.
- 2026-12-18 (spec) The key paths into a transform (`transform.rotation.z` and the like), described in
  https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/Key-ValueCodingExtensions/Key-ValueCodingExtensions.html.
  They are part of the layer's key-value coding, already listed under `QuartzCore/CALayer` in `docs/known-gaps.md`.

- `reflected_type` records `__C.CATransform3D` on the oracle. The target implements a Swift
  structure declared in QuartzCore, so Swift's qualified reflection name is `QuartzCore.CATransform3D`.
  Qualified importer-module reflection remains part of the compatibility contract. Following
  ADR-0248 and the precedent in CoreGraphics/CGAffineTransform, this probe stays unchanged and
  failing until the imported C-type representation is available for CATransform3D. Its golden
  records only the qualified name; layout and unqualified description have separate probes.
