<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Color

The behavior this area covers is in [the memo](../../spec/SwiftUI/Color.md). The pages are those of its table, read 2026-12-23.

## Members that name a type the target does not have (entries in `api-docs/SwiftUI.json`, not declared)

- `Color.gradient` (`AnyGradient`).
- `Color.resolveHDR(in:)` and `Color.ResolvedHDR`. The type's entry is under `SwiftUI/ColorResolvedHDR`; its members are not transcribed.
- `Color: Transferable` and `Color.transferRepresentation` (`TransferRepresentation`, CoreTransferable).
- `Color.init(nsColor:)` takes `NSColor`, which iOS does not have; it has no entry.

These public compile probes wait for those types: `compile_color_gradient` (`AnyGradient`), `compile_color_resolve_hdr` (`Color.ResolvedHDR`) and
`compile_color_transferable` (`Transferable`, `TransferRepresentation`), all under `SwiftUI/Color/`.

`Gradient.ColorSpace` is declared for `mix`; the rest of `Gradient` is not.

## Public probes left failing

- `compile_color_gradient`, `compile_color_resolve_hdr`, `compile_color_transferable`: the types above.

## Declared and trapping, not named by the goal

- `Color.exposureAdjust(_:)`, `Color.headroom(_:)` (iOS 26.0).
- `Color.description` of colors other than component ones and `Resolved`; `Color.cgColor` of a `mix`.

## Not transcribed or not specified

- `Color.Resolved.animatableData`: no page was found under `Color.Resolved`; the `Animatable` conformance does nothing on the target.
- `UIColor.init(_: Color)` is a UIKit extension, not a member of `Color`.
- `ShapeStyle` members (modifiers, gradients, materials, semantic styles) belong to `SwiftUI/ShapeStyle`.
- High contrast and other environment values that may change a system color are not covered.
- An accent color set in an app's asset catalog is not read: `Color.accentColor` is `systemBlue`.

## Not verified against the oracle by any probe

- `Color(_:bundle:)` with a color set that exists, and with a bundle other than the main one: the probe host has no asset catalog. Only a missing name is probed.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Color.swift`:231: `Color.black.description`, `Color.white.description` and `Color.clear.description`: the target prints the component form, which is open, not verified against the oracle.
