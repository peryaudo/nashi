// SPDX-License-Identifier: Apache-2.0

// Normalized premultiplied RGBA (finite channels in 0...alpha, alpha in 0...1).
// The equations and observed artistic-mode
// component functions are described in docs/spec/CoreGraphics/BlendModes.md.
typealias BlendPixel = SIMD4<Double>

enum BlendOperation: Int32, CaseIterable {
    case normal = 0, multiply, screen, overlay, darken, lighten, colorDodge,
         colorBurn, softLight, hardLight, difference, exclusion, hue, saturation,
         color, luminosity, clear, copy, sourceIn, sourceOut, sourceAtop,
         destinationOver, destinationIn, destinationOut, destinationAtop, xor,
         plusDarker, plusLighter

    init(blendModeRawValue: Int32) {
        self = Self(rawValue: blendModeRawValue) ?? .normal
    }

    // Coverage interpolates between the original destination and the composite.
    // Global alpha scales the source before the mode is applied.
    func composite(source: BlendPixel, destination: BlendPixel,
                   coverage: Double = 1, globalAlpha: Double = 1) -> BlendPixel {
        let k = Self.unit(coverage)
        if k == 0 { return destination }
        let s = source * Self.unit(globalAlpha)
        let d = destination
        let sa = s.w
        let da = d.w
        let result: BlendPixel
        switch self {
        case .normal: result = s + d * (1 - sa)
        case .clear: result = .zero
        case .copy: result = s
        case .sourceIn: result = s * da
        case .sourceOut: result = s * (1 - da)
        case .sourceAtop: result = s * da + d * (1 - sa)
        case .destinationOver: result = d + s * (1 - da)
        case .destinationIn: result = d * sa
        case .destinationOut: result = d * (1 - sa)
        case .destinationAtop: result = d * sa + s * (1 - da)
        case .xor: result = s * (1 - da) + d * (1 - sa)
        case .plusLighter:
            let alpha = min(1, sa + da)
            result = Self.clipped(s + d, alpha: alpha)
        case .plusDarker:
            let alpha = min(1, sa + da)
            result = Self.clipped(s + d + BlendPixel(repeating: alpha - sa - da), alpha: alpha)
        default:
            result = artistic(source: s, destination: d)
        }
        return d * (1 - k) + result * k
    }

    private static func unit(_ value: Double) -> Double {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    private static func clipped(_ pixel: BlendPixel, alpha: Double) -> BlendPixel {
        BlendPixel(min(alpha, max(0, pixel.x)), min(alpha, max(0, pixel.y)),
                   min(alpha, max(0, pixel.z)), alpha)
    }

    private func artistic(source: BlendPixel, destination: BlendPixel) -> BlendPixel {
        let sa = source.w
        let da = destination.w
        if sa == 0 { return destination }
        if da == 0 { return source }
        let overlap = sa * da
        let alpha = sa + da - overlap
        let base = source * (1 - da) + destination * (1 - sa)
        let s = SIMD3(source.x, source.y, source.z) / sa
        let d = SIMD3(destination.x, destination.y, destination.z) / da
        let rgb: SIMD3<Double>
        switch self {
        case .hue: rgb = Self.setLuminance(Self.setSaturation(s, Self.saturation(d)), Self.luminance(d))
        case .saturation: rgb = Self.setLuminance(Self.setSaturation(d, Self.saturation(s)), Self.luminance(d))
        case .color: rgb = Self.setLuminance(s, Self.luminance(d))
        case .luminosity: rgb = Self.setLuminance(d, Self.luminance(s))
        default:
            rgb = SIMD3(component(d.x, s.x), component(d.y, s.y), component(d.z, s.z))
        }
        // Dodge and burn can exceed the component range before the composite
        // is clipped. See the translucent byte ramps in the memo (U4).
        return Self.clipped(base + BlendPixel(rgb.x, rgb.y, rgb.z, 0) * overlap, alpha: alpha)
    }

    private func component(_ d: Double, _ s: Double) -> Double {
        switch self {
        case .multiply: return d * s
        case .screen: return d + s - d * s
        case .overlay: return Self.hardLight(source: d, destination: s)
        case .darken: return min(d, s)
        case .lighten: return max(d, s)
        case .colorDodge: return d == 0 ? 0 : d / (1 - s)
        case .colorBurn: return d == 1 ? 1 : 1 - (1 - d) / s
        case .softLight: return d + (2 * s - 1) * d * (1 - d)
        case .hardLight: return Self.hardLight(source: s, destination: d)
        case .difference: return abs(d - s)
        case .exclusion: return d + s - 2 * d * s
        default: preconditionFailure("Expected a separable artistic blend mode")
        }
    }

    private static func hardLight(source s: Double, destination d: Double) -> Double {
        s <= 0.5 ? 2 * d * s : 1 - 2 * (1 - d) * (1 - s)
    }

    private static func luminance(_ rgb: SIMD3<Double>) -> Double {
        0.3 * rgb.x + 0.59 * rgb.y + 0.11 * rgb.z
    }

    private static func saturation(_ rgb: SIMD3<Double>) -> Double {
        max(rgb.x, rgb.y, rgb.z) - min(rgb.x, rgb.y, rgb.z)
    }

    private static func setSaturation(_ rgb: SIMD3<Double>, _ target: Double) -> SIMD3<Double> {
        let span = saturation(rgb)
        if span == 0 { return .zero }
        return (rgb - SIMD3(repeating: min(rgb.x, rgb.y, rgb.z))) * (target / span)
    }

    private static func setLuminance(_ rgb: SIMD3<Double>, _ target: Double) -> SIMD3<Double> {
        let gray = SIMD3<Double>(repeating: target)
        var color = rgb + SIMD3(repeating: target - luminance(rgb))
        let low = min(color.x, color.y, color.z)
        if low < 0 {
            color = gray + (color - gray) * (target / (target - low))
        }
        let high = max(color.x, color.y, color.z)
        if high > 1 {
            color = gray + (color - gray) * ((1 - target) / (high - target))
        }
        return color
    }
}
