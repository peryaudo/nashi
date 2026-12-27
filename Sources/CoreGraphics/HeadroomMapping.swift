// SPDX-License-Identifier: Apache-2.0

// The colors of a gradient or shading whose content headroom is above 1, as
// drawn into a standard-range bitmap (docs/spec/CoreGraphics/Gradients.md, U35).
internal import NashiRuntime
import Glibc

struct HeadroomMapping {
    // The headroom from which colors up to SDR white are mapped no darker.
    private static let fullHeadroom = 8.0
    private static let whiteReduction = 0.65
    private static let exponentReduction = 0.1
    private static let highlightBend = 6.5

    private static let encoded = Colorimetry(primaries: .sRGB)
    private static let linear = Colorimetry(primaries: .sRGB, linear: true)
    private static let wide = Colorimetry(primaries: .itur2020, linear: true)

    let headroom: Double

    // `nil` where there is nothing to map.
    init?(headroom: Float, space: CGColorSpace, destination: CGColorSpace?, member: String) {
        guard headroom > 1 else { return nil }
        // Only extended sRGB drawn into device RGB is recorded; sRGB shares its components.
        guard space.name == CGColorSpace.extendedSRGB,
              destination == CGColorSpaceCreateDeviceRGB() || destination?.rasterSpaceName == CGColorSpace.sRGB
        else { nashiUnimplemented(member) }
        self.headroom = Double(headroom)
    }

    // Scales the linear color so that its largest BT.2020 channel follows the curve.
    // `components` are extended sRGB with alpha last.
    func map(_ components: [CGFloat], member: String) -> [CGFloat] {
        let color = components.dropLast().map { Double($0) }
        let largest = CGColor.convertRGB(color, from: Self.encoded, to: Self.wide).max()!
        guard largest > 0 else { return components }
        let gain = curve(largest, member: member) / largest
        let scaled = CGColor.convertRGB(color, from: Self.encoded, to: Self.linear).map { $0 * gain }
        return CGColor.convertRGB(scaled, from: Self.linear, to: Self.encoded).map { CGFloat($0) }
            + [components.last!]
    }

    // Linear light in, linear light out, with SDR white at 1.
    private func curve(_ value: Double, member: String) -> Double {
        let weight = min(1, log2(headroom) / log2(Self.fullHeadroom))
        let white = 1 - Self.whiteReduction * weight
        if value <= 1 { return white * pow(value, 1 - Self.exponentReduction * weight) }
        if value >= headroom { return 1 }
        // The highlights of a larger headroom follow no rule found.
        guard headroom <= Self.fullHeadroom else { nashiUnimplemented(member) }
        let position = (value - 1) / (headroom - 1)
        return white + (1 - white) * log1p(Self.highlightBend * position) / log1p(Self.highlightBend)
    }
}
