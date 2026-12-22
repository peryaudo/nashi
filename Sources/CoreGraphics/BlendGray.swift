// SPDX-License-Identifier: Apache-2.0

// The byte arithmetic observed on 8-bit gray bitmaps (memo, gray byte arithmetic).
// Pixels hold their gray in the color channels.
extension BlendOperation {
    private typealias Bytes = (gray: Int, alpha: Int)

    private static func bytes(_ pixel: BlendPixel) -> Bytes {
        (Int((pixel.x * 255).rounded()), Int((pixel.w * 255).rounded()))
    }

    private static func pixel(_ bytes: Bytes) -> BlendPixel {
        BlendPixel(Double(bytes.gray), Double(bytes.gray), Double(bytes.gray), Double(bytes.alpha)) / 255
    }

    // Every mode but the nonseparable ones. A bitmap without an alpha byte
    // rounds the covered source up, one with it rounds down.
    func compositeGray(source: BlendPixel, destination: BlendPixel, coverage: UInt8,
                       hasAlphaByte: Bool) -> BlendPixel {
        let c = Int(coverage)
        if c == 0 { return destination }
        let s = Self.bytes(source), d = Self.bytes(destination)
        switch self {
        case .clear, .copy, .sourceIn, .sourceOut, .destinationIn, .destinationAtop:
            let full = composedGray(s, d, hasAlphaByte: hasAlphaByte)
            return Self.pixel((d.gray * (255 - c) / 255 + full.gray * c / 255,
                               d.alpha * (255 - c) / 255 + full.alpha * c / 255))
        default:
            let bias = hasAlphaByte ? 0 : 254
            return Self.pixel(composedGray(((s.gray * c + bias) / 255, (s.alpha * c + bias) / 255), d,
                                           hasAlphaByte: hasAlphaByte))
        }
    }

    // A layer's group already carries the clip's coverage.
    func compositeGray(clippedSource source: BlendPixel, destination: BlendPixel, coverage: UInt8,
                       hasAlphaByte: Bool) -> BlendPixel {
        let d = Self.bytes(destination)
        var result = composedGray(Self.bytes(source), d, hasAlphaByte: hasAlphaByte)
        switch self {
        case .clear, .copy, .sourceIn, .sourceOut, .destinationIn, .destinationAtop:
            let uncovered = 255 - Int(coverage)
            result = (result.gray + d.gray * uncovered / 255, result.alpha + d.alpha * uncovered / 255)
        default: break
        }
        return Self.pixel(result)
    }

    private func composedGray(_ s: Bytes, _ d: Bytes, hasAlphaByte: Bool) -> Bytes {
        let (sa, da) = (s.alpha, d.alpha)
        func porterDuff(_ source: Int, _ destination: Int) -> Bytes {
            (min(255, (s.gray * source + d.gray * destination) / 255),
             min(255, (sa * source + da * destination) / 255))
        }
        switch self {
        case .normal: return porterDuff(255, 255 - sa)
        case .clear: return (0, 0)
        case .copy: return s
        case .sourceIn: return porterDuff(da, 0)
        case .sourceOut: return porterDuff(255 - da, 0)
        case .sourceAtop: return porterDuff(da, 255 - sa)
        case .destinationOver: return porterDuff(255 - da, 255)
        case .destinationIn: return porterDuff(0, sa)
        case .destinationOut: return porterDuff(0, 255 - sa)
        case .destinationAtop: return porterDuff(255 - da, sa)
        case .xor: return porterDuff(255 - da, 255 - sa)
        case .plusLighter: return (min(255, s.gray + d.gray), min(255, sa + da))
        case .plusDarker:
            let alpha = min(255, sa + da)
            return (min(alpha, max(0, s.gray + d.gray + alpha - sa - da)), alpha)
        default:
            if sa == 0 { return d }
            if da == 0 { return s }
            let alpha = (255 * sa + 255 * da - sa * da) / 255
            let outside = s.gray * (255 - da) + d.gray * (255 - sa)
            // With an alpha byte, hard light takes its darkening half up to one
            // level past the middle, where a sum past 255 keeps its low byte.
            if hasAlphaByte && self == .hardLight && 2 * s.gray <= sa + 1 {
                return (((outside + 2 * s.gray * d.gray) / 255) & 255, alpha)
            }
            let blended = component(Double(d.gray) / Double(da), Double(s.gray) / Double(sa))
            let value = (Double(outside) + blended * Double(sa) * Double(da)) / 255
            return (Int(max(0, min(Double(alpha), value))), alpha)
        }
    }

    // The modes whose fills on a premultiplied gray bitmap take the low byte of
    // the source times the coverage, which negates a wholly covered source.
    var wrapsGrayAlphaFill: Bool {
        switch self {
        case .plusDarker, .plusLighter, .colorBurn, .exclusion: true
        default: false
        }
    }

    func compositeWrappedGrayFill(source: BlendPixel, destination: BlendPixel, coverage: UInt8) -> BlendPixel {
        let s = Self.bytes(source), d = Self.bytes(destination)
        let gray = (s.gray * Int(coverage)) & 255, alpha = (s.alpha * Int(coverage)) & 255
        if alpha == 0 { return destination }
        if d.alpha == 0 { return Self.pixel((gray, alpha)) }
        let union = alpha + d.alpha - Int((Double(alpha * d.alpha) / 255).rounded())
        switch self {
        case .plusLighter:
            return Self.pixel((min(255, gray + d.gray), min(255, alpha + d.alpha)))
        case .plusDarker:
            let sum = min(255, alpha + d.alpha)
            let ink = min(255, ((alpha - gray) & 255) + d.alpha - d.gray)
            return Self.pixel(((sum - ink) & 255, sum))
        case .exclusion:
            let value = Double(gray + d.gray) - Double(2 * gray * d.gray) / 255
            return Self.pixel((Int(value.rounded()) & 255, union))
        case .colorBurn:
            let blended = component(min(1, Double(d.gray) / Double(d.alpha)), Double(gray) / Double(alpha))
            let outside = gray * (255 - d.alpha) + d.gray * (255 - alpha)
            let value = (Double(outside) + blended * Double(alpha) * Double(d.alpha)) / 255
            return Self.pixel((Int(max(0, min(255, value.rounded()))), union))
        default:
            preconditionFailure("Expected a wrapping blend mode")
        }
    }

    // destinationAtop of an image on a gray bitmap with an alpha byte keeps the
    // low byte of each negated, undivided sum.
    static func compositeWrappedDestinationAtop(source: BlendPixel, destination: BlendPixel,
                                                coverage: UInt8) -> BlendPixel {
        let s = bytes(source), d = bytes(destination)
        let c = Int(coverage)
        if c == 0 { return destination }
        func channel(_ s: Int, _ d: Int) -> Int {
            let full = -(d * sa + s * (255 - da)) & 255
            return -(d * (255 - c) + full * c) & 255
        }
        let (sa, da) = (s.alpha, d.alpha)
        return pixel((channel(s.gray, d.gray), channel(sa, da)))
    }
}
