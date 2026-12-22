<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreFoundation/Basics

Three public probes fail. Two need `CFData` to be a reference to the `NSMutableData` it was
made from, and it is the value type `Data` (ADR-0266, ADR-0282). They wait for `CoreFoundation/TypesTrial`,
which decides the types.

| Probe | What differs |
|---|---|
| `byte_pointer_of_empty` | `mutable_nil`: an empty `NSMutableData` becomes an empty `Data`, whose pointer is nil. |
| `mutable_data_held_then_appended` | `after_length`, `after_bytes`: the value does not see a later append. |

The third asks which kind a gradient shares its identifier with.

| Probe | What it waits for |
|---|---|
| `type_id_gradient_kind` | `CGGradient` and the name `CFArray` (`CoreGraphics/Gradients`). |

## Probes of other areas that import these functions

Measured 2026-12-22 by building each area for the target. Areas that `conformance/TARGET_AREAS.txt` does not
list were listed for the measurement only; their own items list them. The counts are of the public probes
that import `CoreFoundation`, scoped or whole.

| Area | Import it | Build | Pass | Most of the rest waits for |
|---|---|---|---|---|
| `Combine/FoundationIntegration` | 3 | 0 | 0 | `CFStringCreateWithCString` |
| `CoreFoundation/Basics` | 40 | 39 | 37 | the three probes above |
| `CoreGraphics/BlendModes` | 2 | 1 | 1 | a `CoreGraphics` call signature |
| `CoreGraphics/CGContext` | 82 | 9 | 9 | `CGContext` members and types |
| `CoreGraphics/CGImageInventory` | 53 | 18 | 18 | `CGImageComponentInfo` and other `CGImage` members |
| `CoreGraphics/CGPathInventory` | 1 | 0 | 0 | `CGPath.typeID` |
| `CoreGraphics/ClipMasks` | 208 | 0 | 0 | masks of `CGImage` |
| `CoreGraphics/Gradients` | 181 | 0 | 0 | `CGGradient` |
| `CoreGraphics/Patterns` | 206 | 0 | 0 | `CGPattern` |
| `CoreGraphics/Shading` | 207 | 1 | 0 | `CGShading` and `CGFunction` |
| `ImageIO/ImageDestination` | 390 | 0 | 0 | `CGImageDestination` |
| `ImageIO/ImageSource` | 288 | 288 | 11 | the source's count, property and thumbnail functions |
| `UIKit/UIImageView` | 32 | 31 | 31 | `contentHuggingPriority` |

- Review finding open, not verified against the oracle: `Sources/CoreFoundation/CoreFoundation.swift`:65: CFGetTypeID given a value typed CFString, CFDictionary or CFURL directly, without `as CFTypeRef`: whether it compiles on the target.
