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

    var isNonseparable: Bool {
        switch self {
        case .hue, .saturation, .color, .luminosity: true
        default: false
        }
    }

    // The stored byte of an alpha-only bitmap (memo, alpha-only bitmaps): the
    // Porter-Duff modes treat it as a component of an opaque destination, and the
    // others composite it as alpha.
    func compositeAlphaOnly(source: Double, destination: Double, coverage: Double) -> Double {
        switch self {
        case .sourceIn, .sourceOut, .sourceAtop, .destinationOver, .destinationIn,
             .destinationOut, .destinationAtop, .xor:
            return composite(source: BlendPixel(repeating: source),
                             destination: BlendPixel(destination, destination, destination, 1),
                             coverage: coverage, levels: 255).x
        default:
            return composite(source: BlendPixel(0, 0, 0, source), destination: BlendPixel(0, 0, 0, destination),
                             coverage: coverage, levels: 255).w
        }
    }

    // An image pixel drawn in a layer on an alpha-only bitmap under a mode other than
    // normal and copy (memo, images in a layer on an alpha-only bitmap). `value`
    // is the source alpha an untiled draw composites; `partial` says that the
    // draw has a partly covered pixel anywhere.
    func compositeAlphaOnlyImage(value: Double, alpha: Double, destination d: Double,
                                 coverage: Double, tiled: Bool, partial: Bool) -> Double {
        if tiled {
            let k = Self.unit(coverage)
            let whole: Double
            switch self {
            case .plusDarker, .plusLighter: return min(1, d + alpha * k)
            case .clear, .sourceOut, .destinationOut, .xor: whole = 0
            case .destinationOver, .destinationIn, .destinationAtop: whole = d
            default: whole = alpha
            }
            return d + (whole - d) * k
        }
        if !partial && self == .sourceIn { return alpha }
        if !partial && self == .sourceAtop { return alpha + d * (1 - alpha) }
        return compositeAlphaOnly(source: value, destination: d, coverage: coverage)
    }

    // Ending a layer on an alpha-only bitmap records the destination byte,
    // scaled by the global alpha, composited over that byte and mixed in by the
    // layer's own alpha. The plus modes limit the sum only after that mix.
    func endAlphaOnlyLayer(layer: Double, destination: Double, globalAlpha: Double) -> Double {
        let source = destination * Self.unit(globalAlpha)
        if self == .plusDarker || self == .plusLighter { return min(1, destination + source * layer) }
        let composed = compositeAlphaOnly(source: source, destination: destination, coverage: 1)
        return destination + (composed - destination) * layer
    }

    // A bitmap whose alpha byte is skipped composites as an opaque one, which
    // changes the operation performed; nil leaves the pixels
    // (memo, skipped alpha).
    var onSkippedAlpha: BlendOperation? {
        switch self {
        case .sourceIn: .copy
        case .sourceOut: .clear
        case .sourceAtop: .normal
        case .destinationOver: nil
        case .destinationAtop: .destinationIn
        case .xor: .destinationOut
        default: self
        }
    }

    // Whether the performed operation composites the skipped byte as the
    // destination alpha. The others record the alpha of an opaque destination.
    var compositesSkippedByte: Bool {
        switch self {
        case .normal, .copy, .clear, .destinationIn, .destinationOut, .plusLighter: true
        default: false
        }
    }

    // Whether a transparent group pixel leaves a skipped byte as it is when a
    // layer ends on a gray or an RGB bitmap (memo, skipped alpha).
    func leavesSkippedByte(underTransparentGroupOnGray gray: Bool) -> Bool {
        switch self {
        case .hue, .saturation, .color, .luminosity: true
        case .multiply, .screen, .overlay, .darken, .lighten, .colorDodge, .colorBurn,
             .softLight, .hardLight, .difference, .exclusion: gray
        default: false
        }
    }

    // What all four nonseparable modes record on a premultiplied 8-bit gray bitmap
    // with an alpha byte, the gray held in the color channels (memo, gray bitmaps).
    static func compositeNonseparableGrayAlpha(source: BlendPixel, destination: BlendPixel,
                                               coverage: Double) -> BlendPixel {
        let s = (source * unit(coverage) * 255).rounded(.toNearestOrAwayFromZero) / 255
        if s.w == 0 { return destination }
        if destination.w == 0 { return s }
        var result = s * (1 - destination.w) + destination * (1 - s.w)
        result.w = min(1, 1 - s.w * destination.w + 2.0 / 255)
        return result
    }

    // These modes interpolate by coverage between the destination and the
    // composite; the others scale the source by it (memo, fractional coverage).
    private var interpolatesCoverage: Bool {
        switch self {
        case .clear, .copy, .sourceIn, .sourceOut, .destinationIn, .destinationAtop: true
        default: false
        }
    }

    // Global alpha scales the source before the mode is applied. `levels` is the
    // destination's largest component value: the covered source and the
    // nonseparable modes' arithmetic are quantized to it (memo U4); nil is exact.
    func composite(source: BlendPixel, destination: BlendPixel, coverage: Double = 1,
                   globalAlpha: Double = 1, levels: Double? = nil) -> BlendPixel {
        let k = Self.unit(coverage)
        if k == 0 { return destination }
        var s = source * Self.unit(globalAlpha)
        if !interpolatesCoverage && k < 1 {
            s *= k
            if let levels { s = (s * levels).rounded(.toNearestOrAwayFromZero) / levels }
        }
        let result = full(source: s, destination: destination, levels: levels)
        return interpolatesCoverage ? destination * (1 - k) + result * k : result
    }

    // A group whose content was already clipped, so that its source carries the
    // clip's coverage.
    func composite(clippedSource source: BlendPixel, destination: BlendPixel,
                   coverage: Double, levels: Double) -> BlendPixel {
        let result = full(source: source, destination: destination, levels: levels)
        return interpolatesCoverage ? result + destination * (1 - Self.unit(coverage)) : result
    }

    private func full(source s: BlendPixel, destination d: BlendPixel, levels: Double?) -> BlendPixel {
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
            result = artistic(source: s, destination: d, levels: levels)
        }
        return result
    }

    private static func unit(_ value: Double) -> Double {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    private static func clipped(_ pixel: BlendPixel, alpha: Double) -> BlendPixel {
        BlendPixel(min(alpha, max(0, pixel.x)), min(alpha, max(0, pixel.y)),
                   min(alpha, max(0, pixel.z)), alpha)
    }

    private func artistic(source: BlendPixel, destination: BlendPixel, levels: Double?) -> BlendPixel {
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
        case .hue, .saturation, .color, .luminosity:
            if let levels {
                return quantizedNonseparable(source: source, destination: destination, base: base,
                                             alpha: alpha, levels: levels)
            }
            rgb = nonseparable(s, d, weights: SIMD3(0.3, 0.59, 0.11), limit: 1,
                               saturationRounding: { $0 }, clipRounding: { $0 })
        default:
            rgb = SIMD3(component(d.x, s.x), component(d.y, s.y), component(d.z, s.z))
        }
        // Dodge and burn can exceed the component range before the composite
        // is clipped. See the translucent byte ramps in the memo (U4).
        return Self.clipped(base + BlendPixel(rgb.x, rgb.y, rgb.z, 0) * overlap, alpha: alpha)
    }

    // The integer-like steps that fit the nonseparable goldens (memo U4): the
    // overlap colors and saturation round to the nearest level, the gamut
    // adjustment rounds up and the overlap term rounds down.
    private func quantizedNonseparable(source: BlendPixel, destination: BlendPixel, base: BlendPixel,
                                       alpha: Double, levels: Double) -> BlendPixel {
        func overlapColor(_ color: BlendPixel, _ other: Double) -> SIMD3<Double> {
            SIMD3((color.x * other * levels).rounded(), (color.y * other * levels).rounded(),
                  (color.z * other * levels).rounded())
        }
        let overlap = (source.w * destination.w * levels).rounded()
        let rgb = nonseparable(overlapColor(source, destination.w), overlapColor(destination, source.w),
                               weights: SIMD3(77, 151, 28) / 256, limit: overlap,
                               saturationRounding: { $0.rounded() }, clipRounding: { $0.rounded(.up) })
        let sum = (base * levels).rounded(.toNearestOrAwayFromZero) + BlendPixel(rgb.x.rounded(.down), rgb.y.rounded(.down),
                                                         rgb.z.rounded(.down), 0)
        return Self.clipped(sum / levels, alpha: alpha)
    }

    // `s` and `d` are colors with components in 0...limit.
    private func nonseparable(_ s: SIMD3<Double>, _ d: SIMD3<Double>, weights: SIMD3<Double>,
                              limit: Double, saturationRounding: (Double) -> Double,
                              clipRounding: (Double) -> Double) -> SIMD3<Double> {
        func luminance(_ rgb: SIMD3<Double>) -> Double { (rgb * weights).sum() }
        func setSaturation(_ rgb: SIMD3<Double>, from other: SIMD3<Double>) -> SIMD3<Double> {
            let low = rgb.min(), span = rgb.max() - low, target = other.max() - other.min()
            if span == 0 { return .zero }
            let scaled = (rgb - SIMD3(repeating: low)) * target / span
            return SIMD3(saturationRounding(scaled.x), saturationRounding(scaled.y),
                         saturationRounding(scaled.z))
        }
        func setLuminance(_ rgb: SIMD3<Double>, from other: SIMD3<Double>) -> SIMD3<Double> {
            let target = luminance(other)
            var color = rgb + SIMD3(repeating: target - luminance(rgb))
            let low = color.min(), high = color.max()
            func compress(toward bound: Double, extreme: Double) {
                for i in 0..<3 {
                    color[i] = target + clipRounding((color[i] - target) * (bound - target) / (extreme - target))
                }
            }
            if low < 0 && target != low { compress(toward: 0, extreme: low) }
            if high > limit && high != target { compress(toward: limit, extreme: high) }
            return color
        }
        switch self {
        case .hue: return setLuminance(setSaturation(s, from: d), from: d)
        case .saturation: return setLuminance(setSaturation(d, from: s), from: d)
        case .color: return setLuminance(s, from: d)
        case .luminosity: return setLuminance(d, from: s)
        default: preconditionFailure("Expected a nonseparable blend mode")
        }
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
}
