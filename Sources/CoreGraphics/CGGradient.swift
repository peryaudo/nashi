// SPDX-License-Identifier: Apache-2.0

// Gradient objects, from docs/spec/CoreGraphics/Gradients.md.
internal import NashiRuntime
internal import FoundationEssentials

@frozen
public struct CGGradientDrawingOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let drawsBeforeStartLocation = Self(rawValue: 1)
    public static let drawsAfterEndLocation = Self(rawValue: 2)
}

public final class CGGradient: Hashable {
    // The space the stops are interpolated in, and the ramp of their
    // unpremultiplied components with alpha last.
    let space: CGColorSpace
    let ramp: GradientRamp
    public let contentHeadroom: Float

    public static var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGGradient.self)) }

    private init?(space: CGColorSpace, colors: [[CGFloat]], locations: UnsafePointer<CGFloat>?,
                  headroom: Float? = nil) {
        guard !colors.isEmpty, colors.count > 1 || locations != nil else { return nil }
        let stops = colors.enumerated().map { index, components in
            GradientStop(location: locations.map { Double($0[index]) } ?? Double(index) / Double(colors.count - 1),
                         components: components.map { Double($0) })
        }
        guard let ramp = GradientRamp(stops: stops) else { return nil }
        self.space = space
        self.ramp = ramp
        contentHeadroom = headroom ?? (space.componentRange == .unbounded ? 0 : 1)
    }

    // Splits `count` colors and clamps them as the space stores them (U6).
    private static func colors(in space: CGColorSpace, _ components: UnsafePointer<CGFloat>,
                               _ count: Int, _ member: String) -> [[CGFloat]]? {
        guard count > 0, space.model != .indexed else { return nil }
        guard space.model == .rgb || space.model == .monochrome, space.componentRange != .unknown else {
            nashiUnimplemented(member)
        }
        let width = space.numberOfComponents + 1
        return (0..<count).map { index in
            (0..<width).map { channel in
                let value = components[index * width + channel]
                if space.componentRange == .unbounded && channel < width - 1 { return value }
                return value.isFinite ? CGContext.clamp(value) : value
            }
        }
    }

    public convenience init?(colorSpace: CGColorSpace, colorComponents: UnsafePointer<CGFloat>,
                             locations: UnsafePointer<CGFloat>?, count: Int) {
        guard let colors = Self.colors(in: colorSpace, colorComponents, count,
                                       "CGGradient.init(colorSpace:colorComponents:locations:count:)") else {
            return nil
        }
        self.init(space: colorSpace, colors: colors, locations: locations)
    }

    // U14: only an extended space takes a headroom.
    public convenience init?(headroom: Float, colorSpace: CGColorSpace, colorComponents: UnsafePointer<CGFloat>,
                             locations: UnsafePointer<CGFloat>?, count: Int) {
        guard headroom.isFinite, colorSpace.componentRange == .unbounded,
              let colors = Self.colors(in: colorSpace, colorComponents, count,
                                       "CGGradient.init(headroom:colorSpace:colorComponents:locations:count:)")
        else { return nil }
        self.init(space: colorSpace, colors: colors, locations: locations,
                  headroom: headroom <= 0 ? 0 : max(1, headroom))
    }

    // `colors` is a CFArray, which only Foundation can name.
    public convenience init?<Colors: Sequence>(colorsSpace space: CGColorSpace?, colors: Colors,
                                               locations: UnsafePointer<CGFloat>?) {
        let member = "CGGradient.init(colorsSpace:colors:locations:)"
        if space?.model == .indexed { return nil }
        // U7: without a space the colors are converted to generic RGB.
        let destination = space ?? CGColorSpace.genericRGB
        guard destination.model == .rgb || destination.model == .monochrome,
              destination.componentRange != .unknown else { nashiUnimplemented(member) }
        let values = colors.map { element -> [CGFloat] in
            guard let color = element as? CGColor,
                  let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
                  let components = converted.components else { nashiUnimplemented(member) }
            return components
        }
        self.init(space: destination, colors: values, locations: locations)
    }

    public static func == (lhs: CGGradient, rhs: CGGradient) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}
