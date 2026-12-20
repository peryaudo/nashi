// SPDX-License-Identifier: Apache-2.0

// Solid colors and their color spaces (docs/spec/CoreGraphics/CGColor.md).
import Glibc
internal import NashiRuntime

public final class CGColor: @unchecked Sendable, Hashable {
    private let space: CGColorSpace
    private let values: [CGFloat]

    private static func clamp(_ value: CGFloat) -> CGFloat {
        if value < 0 { return 0 }
        if value > 1 { return 1 }
        return value
    }

    private init(space: CGColorSpace, values: [CGFloat], clamp: Bool = true) {
        self.space = space
        self.values = clamp ? values.enumerated().map { index, value in
            space.extended && index < space.numberOfComponents ? value : Self.clamp(value)
        } : values
    }

    public convenience init?(colorSpace space: CGColorSpace, components: UnsafePointer<CGFloat>) {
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
        return CGColor(space: space, values: Array(values.dropLast()) + [alpha], clamp: false)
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
                result = exp2f(exponent)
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
        value < 1 / 32 ? value / 16 : pow(value, 1.8)
    }

    // The direct generic RGB-to-gray matrix has its own measured coefficients
    // (spec memo U39), rather than the product of the RGB and gray matrices.
    private static func genericRGBLuminance(_ rgb: [Double]) -> Double {
        let channels = rgb.map { value -> Float in
            let channel = Float(value)
            if channel <= 1 / 32 { return channel / 16 }
            return exp2f(log2f(channel) * Float(1.8))
        }
        let redGreen = (0.6736297607421875 * channels[1])
            .addingProduct(0.241912841796875, channels[0])
        return Double(redGreen.addingProduct(0.0844573974609375, channels[2]))
    }

    private static func genericEncoded(_ value: Double) -> Double {
        let channel = Float(value)
        if channel < 1 / 512 { return Double(channel * 16) }
        return Double(exp2f(log2f(channel) * (1 / Float(1.8))))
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
        guard [CGColorSpaceModel.rgb, .monochrome].contains(space.model),
              [CGColorSpaceModel.rgb, .monochrome].contains(destination.model) else {
            nashiUnimplemented("CGColor.converted(to:intent:options:)")
        }
        let input = values.dropLast().map { Double($0) }
        let sourceGray = space.model == .monochrome
        let destinationGray = destination.model == .monochrome
        let sourceGeneric = space == CGColorSpace.genericRGB || space == CGColorSpace.genericGray
        let destinationGeneric = destination == CGColorSpace.genericRGB || destination == CGColorSpace.genericGray

        // The device and corresponding bounded named space share their components.
        if sourceGray == destinationGray && !sourceGeneric && !destinationGeneric &&
            !space.extended && !destination.extended {
            return CGColor(space: destination, values: values, clamp: false)
        }

        if sourceGray && sourceGeneric && !destinationGeneric && !destination.linear {
            let value = CGFloat(Self.convertedGenericGray(input[0]))
            let components = Array(repeating: value, count: destination.numberOfComponents)
            return CGColor(space: destination, values: components + [alpha], clamp: false)
        }

        var channels: [Double]
        if space.linear {
            channels = input.map { Double(Float($0)) }
        } else if sourceGeneric {
            channels = input.map(Self.genericLinear)
        } else if destination.linear {
            channels = input.map(Self.decodedLinearSpace)
        } else {
            channels = input.map { Self.linear($0, gray: sourceGray) }
        }
        if sourceGray && !destinationGray {
            channels = Array(repeating: channels[0], count: 3)
        } else if space == CGColorSpace.genericRGB && !destinationGray {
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
        let encoded = destination.linear ? channels : channels.map(destinationGeneric ? Self.genericEncoded : Self.encoded)
        var components = encoded.map { CGFloat(Float($0)) }
        if !destination.extended { components = components.map(Self.clamp) }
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

// As in Foundation's NSNumber, a convenience initializer can return a shared instance.
private protocol SharedInstanceInitializable {}

extension SharedInstanceInitializable {
    fileprivate init(shared instance: Self) {
        self = instance
    }
}

public final class CGColorSpace: @unchecked Sendable, Hashable, SharedInstanceInitializable {
    private let identifier: String?
    fileprivate let extended: Bool
    fileprivate let linear: Bool
    public let model: CGColorSpaceModel
    public let baseColorSpace: CGColorSpace?
    public let colorTable: [UInt8]?

    private init(identifier: String?, model: CGColorSpaceModel, extended: Bool = false, linear: Bool = false, base: CGColorSpace? = nil, table: [UInt8]? = nil) {
        self.identifier = identifier
        self.extended = extended
        self.linear = linear
        self.baseColorSpace = base
        self.colorTable = table
        self.model = model
    }

    fileprivate static let deviceRGB = CGColorSpace(identifier: "kCGColorSpaceDeviceRGB", model: .rgb)
    fileprivate static let deviceGray = CGColorSpace(identifier: "kCGColorSpaceDeviceGray", model: .monochrome)
    fileprivate static let genericRGB = CGColorSpace(identifier: "kCGColorSpaceGenericRGB", model: .rgb)
    fileprivate static let genericGray = CGColorSpace(identifier: "kCGColorSpaceGenericGray", model: .monochrome)

    // U6–U11 and the additional space identity probes establish repeated-lookup identity.
    private static let namedSpaces: [CFString: CGColorSpace] = {
        let spaces = [deviceRGB, deviceGray, genericRGB, genericGray,
                      CGColorSpace(identifier: sRGB, model: .rgb),
                      CGColorSpace(identifier: genericCMYK, model: .cmyk),
                      CGColorSpace(identifier: extendedSRGB, model: .rgb, extended: true),
                      CGColorSpace(identifier: genericGrayGamma2_2, model: .monochrome),
                      CGColorSpace(identifier: extendedGray, model: .monochrome, extended: true),
                      CGColorSpace(identifier: "kCGColorSpaceExtendedLinearSRGB", model: .rgb, extended: true, linear: true),
                      CGColorSpace(identifier: "kCGColorSpaceExtendedLinearGray", model: .monochrome, extended: true, linear: true)]
        return Dictionary(uniqueKeysWithValues: spaces.map { ($0.identifier!, $0) })
    }()

    public convenience init?(name: CFString) {
        guard let space = Self.namedSpaces[name] else { return nil }
        self.init(shared: space)
    }

    // Indexed storage and equality follow ColorSpaces X1–X7.
    public convenience init?(indexedBaseSpace baseSpace: CGColorSpace, last lastIndex: Int, colorTable: UnsafePointer<UInt8>) {
        guard baseSpace.model != .indexed, (0...255).contains(lastIndex) else { return nil }
        let table = Array(UnsafeBufferPointer(start: colorTable, count: (lastIndex + 1) * baseSpace.numberOfComponents))
        self.init(identifier: nil, model: .indexed, base: baseSpace, table: table)
    }
    public static let genericCMYK: CFString = "kCGColorSpaceGenericCMYK"
    public static let sRGB: CFString = "kCGColorSpaceSRGB"
    public static let extendedSRGB: CFString = "kCGColorSpaceExtendedSRGB"
    public static let genericGrayGamma2_2: CFString = "kCGColorSpaceGenericGrayGamma2_2"
    public static let extendedGray: CFString = "kCGColorSpaceExtendedGray"
    public var name: CFString? { identifier }
    public var numberOfComponents: Int {
        switch model {
        case .rgb: return 3
        case .cmyk: return 4
        default: return 1
        }
    }

    public static func == (lhs: CGColorSpace, rhs: CGColorSpace) -> Bool {
        lhs.identifier == rhs.identifier && lhs.baseColorSpace == rhs.baseColorSpace && lhs.colorTable == rhs.colorTable
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
        hasher.combine(baseColorSpace)
        hasher.combine(colorTable)
    }
}

public func CGColorSpaceCreateDeviceRGB() -> CGColorSpace { CGColorSpace.deviceRGB }
public func CGColorSpaceCreateDeviceGray() -> CGColorSpace { CGColorSpace.deviceGray }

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
