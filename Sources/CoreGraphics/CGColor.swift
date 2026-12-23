// SPDX-License-Identifier: Apache-2.0

// Solid colors and their color spaces (docs/spec/CoreGraphics/CGColor.md).
import Glibc
internal import NashiRuntime

public final class CGColor: @unchecked Sendable, Hashable {
    private let space: CGColorSpace
    private let values: [CGFloat]
    public let pattern: CGPattern?

    private static func clamp(_ value: CGFloat) -> CGFloat {
        if value < 0 { return 0 }
        if value > 1 { return 1 }
        return value
    }

    private init(space: CGColorSpace, values: [CGFloat], clamp: Bool = true, pattern: CGPattern? = nil) {
        self.space = space
        self.pattern = pattern
        self.values = clamp ? Self.stored(values, in: space) : values
    }

    private static func stored(_ values: [CGFloat], in space: CGColorSpace) -> [CGFloat] {
        let alpha = Self.clamp(values[values.count - 1])
        if let table = space.colorTable, let base = space.baseColorSpace {
            // The index is rounded half up and held within the table (ColorSpaces X8).
            let last = table.count / base.numberOfComponents - 1
            let index = values[0].isNaN ? 0 : min(max((values[0] + 0.5).rounded(.down), 0), CGFloat(last))
            return [index, alpha]
        }
        if space.model == .lab { nashiUnimplemented("CGColor.init(colorSpace:components:)") }
        let components = values.dropLast()
        switch space.componentRange {
        case .unbounded: return components + [alpha]
        case .unit: return components.map(Self.clamp) + [alpha]
        case .unknown:
            if components.contains(where: { $0 < 0 || $0 > 1 }) {
                nashiUnimplemented("CGColor.init(colorSpace:components:)")
            }
            return components + [alpha]
        }
    }

    // U57: a space that does not suit the pattern is replaced by one that does,
    // a gray one for a stencil, which is then black.
    public convenience init?(patternSpace space: CGColorSpace, pattern: CGPattern,
                             components: UnsafePointer<CGFloat>) {
        guard space.model == .pattern else { return nil }
        if pattern.isColored {
            let own = space.baseColorSpace == nil ? space : CGColorSpace(patternBaseSpace: nil)!
            self.init(space: own, values: [Self.clamp(components[0])], clamp: false, pattern: pattern)
        } else if let base = space.baseColorSpace {
            let values = Array(UnsafeBufferPointer(start: components, count: base.numberOfComponents + 1))
            self.init(space: space, values: Self.stored(values, in: base), clamp: false, pattern: pattern)
        } else {
            self.init(space: CGColorSpace(patternBaseSpace: CGColorSpaceCreateDeviceGray())!,
                      values: [0, 1], clamp: false, pattern: pattern)
        }
    }

    public convenience init?(colorSpace space: CGColorSpace, components: UnsafePointer<CGFloat>) {
        // A color of a pattern space without a pattern is not observed.
        if space.model == .pattern { nashiUnimplemented("CGColor.init(colorSpace:components:)") }
        self.init(space: space, values: Array(UnsafeBufferPointer(start: components, count: space.numberOfComponents + 1)))
    }

    public convenience init(gray: CGFloat, alpha: CGFloat) {
        self.init(space: CGColorSpace.genericGray, values: [gray, alpha])
    }

    public convenience init(genericGrayGamma2_2Gray gray: CGFloat, alpha: CGFloat) {
        self.init(space: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!, values: [gray, alpha])
    }

    public convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        self.init(space: CGColorSpace.genericRGB, values: [red, green, blue, alpha])
    }

    public convenience init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        self.init(space: CGColorSpace(name: CGColorSpace.sRGB)!, values: [red, green, blue, alpha])
    }

    public var alpha: CGFloat { values[values.count - 1] }
    public var colorSpace: CGColorSpace? { space }
    public var components: [CGFloat]? { values }
    public var numberOfComponents: Int { values.count }

    public func copy() -> CGColor? { self }

    public func copy(alpha: CGFloat) -> CGColor? {
        if alpha == self.alpha { return self }
        return CGColor(space: space, values: Array(values.dropLast()) + [alpha], clamp: false, pattern: pattern)
    }

    // The power behind the oracle's Float components: exp2(exponent * log2(x))
    // in Float, the fraction taken through the degree 7 Taylor polynomial of
    // exp2 (spec memo, "The arithmetic of a conversion").
    private static func power(_ x: Float, _ exponent: Float) -> Float {
        if x.isNaN { return x }
        if x <= 0 { return 0 }
        let product = log2f(x) * exponent
        if product >= 128 { return .infinity }
        if product < -150 { return 0 }
        let whole = rintf(product)
        let fraction = product - whole
        var sum: Float = 1.52527338e-5
        for coefficient: Float in [1.54035304e-4, 1.33335581e-3, 9.61812911e-3, 5.55041087e-2,
                                   2.40226507e-1, 6.93147181e-1, 1] {
            sum = sum * fraction + coefficient
        }
        return Float(sign: .plus, exponent: Int(whole), significand: sum)
    }

    private static func linear(_ value: Double, gray: Bool) -> Double {
        let magnitude = abs(value)
        let maximum = Double(Float.greatestFiniteMagnitude)
        if magnitude <= 0.04045 { return value / 12.92 }
        let result: Double
        if gray {
            let power = pow(magnitude + 0.055, 2.4)
            result = (power > maximum ? maximum : power) / pow(1.055, 2.4)
        } else {
            let power = pow((magnitude + 0.055) / 1.055, 2.4)
            result = power > maximum ? maximum : power
        }
        return copysign(result, value)
    }

    // A separated conversion to a linear space has an observable Float power
    // overflow boundary, before the encoded destination's transfer function.
    private static func decodedLinearSpace(_ value: Double) -> Double {
        let magnitude = abs(Float(value))
        let result: Float
        if magnitude <= 0.04045 {
            result = magnitude * (1 / Float(12.92))
        } else {
            let base = Float(0.055 / 1.055).addingProduct(Float(1 / 1.055), magnitude)
            let exponent = log2f(base) * 2.4
            let overflowBoundary = Float(Float.greatestFiniteMagnitude.exponent + 1)
            if exponent > overflowBoundary {
                result = Float.greatestFiniteMagnitude
            } else if exponent == overflowBoundary {
                result = .nan
            } else {
                result = power(base, 2.4)
            }
        }
        return Double(copysignf(result, Float(value)))
    }

    private static func encoded(_ value: Double) -> Double {
        let magnitude = abs(value)
        let result = magnitude <= 0.0031308 ? 12.92 * magnitude : 1.055 * pow(magnitude, 1 / 2.4) - 0.055
        return copysign(result, value)
    }

    private static func genericLinear(_ value: Double) -> Double {
        let channel = Float(value)
        return Double(channel < 1 / 32 ? channel / 16 : power(channel, 1.8))
    }

    // The direct generic RGB-to-gray matrix has its own measured coefficients
    // (spec memo U39), rather than the product of the RGB and gray matrices.
    private static func genericRGBLuminance(_ rgb: [Double]) -> Double {
        let channels = rgb.map { value -> Float in
            let channel = Float(value)
            if channel <= 1 / 32 { return channel / 16 }
            return power(channel, 1.8)
        }
        let redGreen = (0.6736297607421875 * channels[1])
            .addingProduct(0.241912841796875, channels[0])
        return Double(redGreen.addingProduct(0.0844573974609375, channels[2]))
    }

    private static func genericEncoded(_ value: Double) -> Double {
        let channel = Float(value)
        if channel < 1 / 512 { return Double(channel * 16) }
        return Double(power(channel, 1 / 1.8))
    }

    // The generic gray conversion uses a Float power and then the sRGB curve.
    private static func convertedGenericGray(_ value: Double) -> Double {
        let gray = Float(value)
        let linear = gray < 1 / 32 ? gray / 16 : powf(gray, 1.8)
        let encoded: Float = linear <= 0.0031308
            ? 12.92 * linear
            : 1.055 * powf(linear, 1 / 2.4) - 0.055
        return Double(linear >= 1 ? 1 : encoded)
    }

    // Linear RGB primary observations in the spec memo give the matrix columns.
    private static func fromGenericRGB(_ rgb: [Double]) -> [Double] {
        let (r, g, b) = (rgb[0], rgb[1], rgb[2])
        return [1.025241732597351 * r - 0.026545243337750435 * g + 0.0013035525334998965 * b,
                0.019400764256715775 * r + 0.9480088353157043 * g + 0.032590351998806 * b,
                -0.0017621302977204323 * r - 0.001434493693523109 * g + 1.0031965970993042 * b]
    }

    private static func toGenericRGB(_ rgb: [Double]) -> [Double] {
        let (r, g, b) = (Float(rgb[0]), Float(rgb[1]), Float(rgb[2]))
        // The primary and low mixed linear ramps determine the inverse coefficients
        // and constrain the Float accumulation (spec memo U36–U37).
        let red = (0.02729376219213009 * g).addingProduct(0.9748595952987671, r)
        let green = (1.0542303323745728 * g).addingProduct(-0.020008111372590065, r)
        let blue = (0.001555427210405469 * g).addingProduct(0.001683750539086759, r)
        return [Double(red.addingProduct(-0.0021534201223403215, b)),
                Double(green.addingProduct(-0.034222252666950226, b)),
                Double(blue.addingProduct(0.9967608451843262, b))]
    }

    // Linear-light matrices between the sRGB and Display P3 primaries (both
    // D65), as tabulated in CSS Color 4, https://www.w3.org/TR/css-color-4/.
    private static let p3ToSRGB: [[Double]] = [
        [1.2249401763, -0.2249401763, 0],
        [-0.0420569547, 1.0420569547, 0],
        [-0.0196375546, -0.0786360456, 1.0982736001]]
    private static let sRGBToP3: [[Double]] = [
        [0.8224619687, 0.1775380313, 0],
        [0.0331941989, 0.9668058011, 0],
        [0.0170826307, 0.0723974407, 0.9105199286]]

    private static func apply(_ matrix: [[Double]], _ rgb: [Double]) -> [Double] {
        matrix.map { $0[0] * rgb[0] + $0[1] * rgb[1] + $0[2] * rgb[2] }
    }

    // Converts encoded components between the bitmap RGB spaces. Both curves are
    // sRGB's, mirrored for negative extended values.
    package static func nashiConvertRGB(_ rgb: [Double], fromP3: Bool, toP3: Bool) -> [Double] {
        guard fromP3 != toP3 else { return rgb }
        return apply(fromP3 ? p3ToSRGB : sRGBToP3, rgb.map { linear($0, gray: false) }).map(encoded)
    }

    public func converted(
        to requested: CGColorSpace, intent: CGColorRenderingIntent, options: CFDictionary?
    ) -> CGColor? {
        let destination: CGColorSpace
        if requested == CGColorSpace.deviceRGB {
            destination = CGColorSpace(name: CGColorSpace.sRGB)!
        } else if requested == CGColorSpace.deviceGray {
            destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
        } else {
            destination = requested
        }
        if space == requested && requested == destination { return self }
        if let table = space.colorTable, let base = space.baseColorSpace, base.converts {
            // Index 0 converts as the first entry and any other as the last (ColorSpaces X8).
            let count = base.numberOfComponents
            let entry = values[0] == 0 ? table.prefix(count) : table.suffix(count)
            let color = CGColor(space: base, values: entry.map { CGFloat($0) / 255 } + [alpha])
            return color.converted(to: requested, intent: intent, options: options)
        }
        let fromP3 = space.name == CGColorSpace.displayP3
        let toP3 = destination.name == CGColorSpace.displayP3
        // A conversion into linear generic RGB from another space is not recorded.
        guard space.converts || fromP3, destination.converts || toP3,
              destination != CGColorSpace.linearGenericRGB,
              [CGColorSpaceModel.rgb, .monochrome].contains(space.model),
              [CGColorSpaceModel.rgb, .monochrome].contains(destination.model) else {
            nashiUnimplemented("CGColor.converted(to:intent:options:)")
        }
        let input = values.dropLast().map { Double($0) }
        let sourceGray = space.model == .monochrome
        let destinationGray = destination.model == .monochrome
        let sourceGeneric = space == CGColorSpace.genericRGB || space == CGColorSpace.genericGray
            || space == CGColorSpace.linearGenericRGB
        let destinationGeneric = destination == CGColorSpace.genericRGB || destination == CGColorSpace.genericGray

        // The device and corresponding bounded named space share their components.
        if sourceGray == destinationGray && !sourceGeneric && !destinationGeneric && fromP3 == toP3 &&
            space.componentRange == .unit && destination.componentRange == .unit &&
            space.isLinear == destination.isLinear {
            return CGColor(space: destination, values: values, clamp: false)
        }

        if sourceGray && sourceGeneric && !destinationGeneric && !destination.isLinear {
            let value = CGFloat(Self.convertedGenericGray(input[0]))
            let components = Array(repeating: value, count: destination.numberOfComponents)
            return CGColor(space: destination, values: components + [alpha], clamp: false)
        }

        // Encoded RGB spaces on the sRGB curve take each component through one
        // power of 1.
        if !sourceGray && !destinationGray && !sourceGeneric && !destinationGeneric &&
            !space.isLinear && !destination.isLinear && fromP3 == toP3 {
            var components = input.map { CGFloat(copysignf(Self.power(abs(Float($0)), 1), Float($0))) }
            if destination.componentRange == .unit || toP3 { components = components.map(Self.clamp) }
            return CGColor(space: destination, values: components + [alpha], clamp: false)
        }

        var channels: [Double]
        if space.isLinear {
            channels = input.map { Double(Float($0)) }
        } else if sourceGeneric {
            channels = input.map(Self.genericLinear)
        } else if destination.isLinear {
            channels = input.map(Self.decodedLinearSpace)
        } else {
            channels = input.map { Self.linear($0, gray: sourceGray) }
        }
        if fromP3 { channels = Self.apply(Self.p3ToSRGB, channels) }
        if sourceGray && !destinationGray {
            channels = Array(repeating: channels[0], count: 3)
        } else if space == CGColorSpace.linearGenericRGB || space == CGColorSpace.genericRGB && !destinationGray {
            channels = Self.fromGenericRGB(channels)
        }
        if space == CGColorSpace.genericRGB && destinationGray {
            channels = [Self.genericRGBLuminance(input)]
        } else if !sourceGray && destinationGray {
            let r = Float(channels[0])
            let g = Float(channels[1])
            let b = Float(channels[2])
            let redGreen = (0.7168950438499451 * g).addingProduct(0.2224951982498169, r)
            channels = [Double(redGreen.addingProduct(0.06060975790023804, b))]
        } else if destination == CGColorSpace.genericRGB && !sourceGray {
            channels = Self.toGenericRGB(channels)
        }
        if toP3 { channels = Self.apply(Self.sRGBToP3, channels) }
        let encoded = destination.isLinear ? channels : channels.map(destinationGeneric ? Self.genericEncoded : Self.encoded)
        var components = encoded.map { CGFloat(Float($0)) }
        if destination.componentRange == .unit || toP3 { components = components.map(Self.clamp) }
        return CGColor(space: destination, values: components + [alpha], clamp: false)
    }

    public static func == (lhs: CGColor, rhs: CGColor) -> Bool {
        lhs === rhs || (lhs.space == rhs.space &&
            lhs.values.map { Double($0).bitPattern } == rhs.values.map { Double($0).bitPattern })
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(space)
        for value in values { hasher.combine(Double(value).bitPattern) }
    }
}

extension CGColorSpaceModel: RawRepresentable {
    public init?(rawValue: Int32) {
        self = unsafeBitCast(rawValue, to: CGColorSpaceModel.self)
    }
}

extension CGColorRenderingIntent: RawRepresentable {
    public init?(rawValue: Int32) {
        self = unsafeBitCast(rawValue, to: CGColorRenderingIntent.self)
    }
}
