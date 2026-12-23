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
        let components = values.dropLast()
        if space.model == .lab {
            // What becomes of components outside these ranges is not recorded.
            guard space.convertedLabChroma(0) != nil, (0...100).contains(values[0]),
                  values[1...2].allSatisfy({ (-128...127).contains($0) }) else {
                nashiUnimplemented("CGColor.init(colorSpace:components:)")
            }
            return components + [alpha]
        }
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

    // Linear BT.2020 to and from linear sRGB (both D65), by the primaries of
    // ITU-R BT.2020 and BT.709 (https://www.itu.int/rec/R-REC-BT.2087).
    private static let itur2020ToSRGB: [[Double]] = [
        [1.6604910021, -0.5876411388, -0.0728498633],
        [-0.1245504745, 1.1328998971, -0.0083494226],
        [-0.0181507634, -0.1005788980, 1.1187296614]]
    private static let sRGBToITUR2020: [[Double]] = [
        [0.6274038959, 0.3292830384, 0.0433130657],
        [0.0690972894, 0.9195403951, 0.0113623156],
        [0.0163914389, 0.0880133079, 0.8955952532]]

    // XYZ relative to D50 and linear sRGB, between whose white points the Bradford
    // transform leads (ICC.1, https://www.color.org/specification/ICC.1-2022-05.pdf, Annex E).
    private static let xyzToSRGB: [[Double]] = [
        [3.1338561, -1.6168667, -0.4906146],
        [-0.9787684, 1.9161415, 0.0334540],
        [0.0719453, -0.2289914, 1.4052427]]
    private static let sRGBToXYZ: [[Double]] = [
        [0.4360747, 0.3850649, 0.1430804],
        [0.2225045, 0.7168786, 0.0606169],
        [0.0139322, 0.0971045, 0.7141733]]

    // XYZ relative to the white of Lab to linear sRGB, by the colorants of the sRGB profile
    // of IEC 61966-2-1 in the s15Fixed16 numbers of ICC.1 (ColorSpaces memo, "Lab").
    private static let relativeXYZToSRGB: [[Double]] = [
        [3.0221590810, -1.6173431007, -0.4048159803],
        [-0.9438242062, 1.9162211062, 0.0276031000],
        [0.0694117506, -0.2289788622, 1.1595671115]]

    // The CIE 1976 L*a*b* formulas, inverted.
    private static func linearSRGB(lightness: Double, a: Double, b: Double) -> [Double] {
        let fy = (lightness + 16) / 116
        let edge = 6.0 / 29
        let relative = [fy + a / 500, fy, fy - b / 200].map { f in
            f > edge ? f * f * f : 3 * edge * edge * (f - 4.0 / 29)
        }
        return apply(relativeXYZToSRGB, relative)
    }

    // An indexed color over generic Lab converts into sRGB in bytes: the entry's bytes are
    // read over L 0...100 and a, b -127.5...127.5 (ColorSpaces memo, "Lab").
    private func converted(labEntry entry: ArraySlice<UInt8>, to destination: CGColorSpace) -> CGColor {
        guard destination.name == CGColorSpace.sRGB || destination.name == CGColorSpace.extendedSRGB else {
            nashiUnimplemented("CGColor.converted(to:intent:options:)")
        }
        let bytes = entry.map(Double.init)
        let linear = Self.linearSRGB(lightness: bytes[0] * 100 / 255, a: bytes[1] - 127.5, b: bytes[2] - 127.5)
        let components = linear.map { value in
            CGFloat(Float((Self.clamp(CGFloat(Self.encoded(value))) * 255).rounded()) / 255)
        }
        return CGColor(space: destination, values: components + [alpha], clamp: false)
    }

    private static func toSRGB(_ rgb: [Double], from primaries: Colorimetry.Primaries) -> [Double] {
        switch primaries {
        case .sRGB: return rgb
        case .displayP3: return apply(p3ToSRGB, rgb)
        case .itur2020: return apply(itur2020ToSRGB, rgb)
        case .xyz: return apply(xyzToSRGB, rgb)
        }
    }

    private static func fromSRGB(_ rgb: [Double], to primaries: Colorimetry.Primaries) -> [Double] {
        switch primaries {
        case .sRGB: return rgb
        case .displayP3: return apply(sRGBToP3, rgb)
        case .itur2020: return apply(sRGBToITUR2020, rgb)
        case .xyz: return apply(sRGBToXYZ, rgb)
        }
    }

    // A pure power curve, mirrored for negative extended values.
    private static func power(_ value: Double, gamma: Double) -> Double {
        copysign(pow(abs(value), gamma), value)
    }

    private static func apply(_ matrix: [[Double]], _ rgb: [Double]) -> [Double] {
        matrix.map { $0[0] * rgb[0] + $0[1] * rgb[1] + $0[2] * rgb[2] }
    }

    // Converts encoded RGB samples, without the rounding of a color's components.
    // Negative extended values mirror the curves.
    static func convertRGB(_ rgb: [Double], from source: Colorimetry, to target: Colorimetry) -> [Double] {
        guard source != target else { return rgb }
        var channels = rgb
        if let gamma = source.gamma {
            channels = rgb.map { power($0, gamma: gamma) }
        } else if !source.linear {
            channels = rgb.map { linear($0, gray: false) }
        }
        if source.primaries != target.primaries {
            channels = fromSRGB(toSRGB(channels, from: source.primaries), to: target.primaries)
        }
        if let gamma = target.gamma { return channels.map { power($0, gamma: 1 / gamma) } }
        return target.linear ? channels : channels.map(encoded)
    }

    package static func nashiConvertRGB(_ rgb: [Double], fromP3: Bool, toP3: Bool) -> [Double] {
        convertRGB(rgb, from: Colorimetry(primaries: fromP3 ? .displayP3 : .sRGB),
                   to: Colorimetry(primaries: toP3 ? .displayP3 : .sRGB))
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
        if let table = space.colorTable, let base = space.baseColorSpace {
            // Index 0 converts as the first entry and any other as the last (ColorSpaces X8).
            let count = base.numberOfComponents
            let entry = values[0] == 0 ? table.prefix(count) : table.suffix(count)
            if base.name == CGColorSpace.genericLab { return converted(labEntry: entry, to: destination) }
            // How a table byte scales into XYZ is not established.
            if let colorimetry = base.colorimetry, colorimetry.primaries != .xyz {
                let color = CGColor(space: base, values: entry.map { CGFloat($0) / 255 } + [alpha])
                return color.converted(to: requested, intent: intent, options: options)
            }
        }
        // Lab enters the conversion as linear sRGB.
        var input = values.dropLast().map { Double($0) }
        var lab: Colorimetry?
        if space.model == .lab, let a = space.convertedLabChroma(input[1]),
           let b = space.convertedLabChroma(input[2]) {
            input = Self.linearSRGB(lightness: input[0], a: a, b: b)
            lab = Colorimetry(linear: true)
        }
        // A conversion into linear generic RGB from another space is not recorded.
        guard let source = lab ?? space.colorimetry, let target = destination.colorimetry,
              destination != CGColorSpace.linearGenericRGB else {
            nashiUnimplemented("CGColor.converted(to:intent:options:)")
        }
        let samePrimaries = source.primaries == target.primaries
        let sameCurve = source.linear == target.linear && source.gamma == target.gamma
        let sourceGray = space.model == .monochrome
        let destinationGray = destination.model == .monochrome
        let sourceGeneric = space == CGColorSpace.genericRGB || space == CGColorSpace.genericGray
            || space == CGColorSpace.linearGenericRGB
        let destinationGeneric = destination == CGColorSpace.genericRGB || destination == CGColorSpace.genericGray

        // The device and corresponding bounded named space share their components.
        if lab == nil && sourceGray == destinationGray && !sourceGeneric && !destinationGeneric && samePrimaries &&
            sameCurve && space.componentRange == .unit && destination.componentRange == .unit {
            return CGColor(space: destination, values: values, clamp: false)
        }

        if sourceGray && sourceGeneric && !destinationGeneric && !target.linear && target.gamma == nil {
            let value = CGFloat(Self.convertedGenericGray(input[0]))
            let components = Array(repeating: value, count: destination.numberOfComponents)
            return CGColor(space: destination, values: components + [alpha], clamp: false)
        }

        // Encoded RGB spaces on the sRGB curve take each component through one
        // power of 1.
        if !sourceGray && !destinationGray && !sourceGeneric && !destinationGeneric &&
            !source.linear && !target.linear && source.gamma == nil && target.gamma == nil && samePrimaries {
            var components = input.map { CGFloat(copysignf(Self.power(abs(Float($0)), 1), Float($0))) }
            if destination.componentRange == .unit { components = components.map(Self.clamp) }
            return CGColor(space: destination, values: components + [alpha], clamp: false)
        }

        var channels: [Double]
        if source.linear {
            channels = input.map { Double(Float($0)) }
        } else if sourceGeneric {
            channels = input.map(Self.genericLinear)
        } else if let gamma = source.gamma {
            channels = input.map { Self.power($0, gamma: gamma) }
        } else if target.linear {
            channels = input.map(Self.decodedLinearSpace)
        } else {
            channels = input.map { Self.linear($0, gray: sourceGray) }
        }
        if !samePrimaries { channels = Self.toSRGB(channels, from: source.primaries) }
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
        if !samePrimaries { channels = Self.fromSRGB(channels, to: target.primaries) }
        let encoded: [Double]
        if target.linear {
            encoded = channels
        } else if destinationGeneric {
            encoded = channels.map(Self.genericEncoded)
        } else if let gamma = target.gamma {
            encoded = channels.map { Self.power($0, gamma: 1 / gamma) }
        } else {
            encoded = channels.map(Self.encoded)
        }
        var components = encoded.map { CGFloat(Float($0)) }
        if destination.componentRange == .unit { components = components.map(Self.clamp) }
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
