// SPDX-License-Identifier: Apache-2.0

// Solid colors and their color spaces (docs/spec/CoreGraphics/CGColor.md).
import Glibc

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
        } else if space == CGColorSpace.genericRGB {
            channels = Self.fromGenericRGB(channels)
        }
        if !sourceGray && destinationGray {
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

public final class CGColorSpace: @unchecked Sendable, Hashable {
    private let identifier: String
    fileprivate let extended: Bool
    fileprivate let linear: Bool
    public let model: CGColorSpaceModel

    private init(identifier: String, model: CGColorSpaceModel, extended: Bool = false, linear: Bool = false) {
        self.identifier = identifier
        self.model = model
        self.extended = extended
        self.linear = linear
    }

    fileprivate static let deviceRGB = CGColorSpace(identifier: "kCGColorSpaceDeviceRGB", model: .rgb)
    fileprivate static let deviceGray = CGColorSpace(identifier: "kCGColorSpaceDeviceGray", model: .monochrome)
    fileprivate static let genericRGB = CGColorSpace(identifier: "kCGColorSpaceGenericRGB", model: .rgb)
    fileprivate static let genericGray = CGColorSpace(identifier: "kCGColorSpaceGenericGray", model: .monochrome)

    public convenience init?(name: CFString) {
        switch name {
        case Self.sRGB, Self.deviceRGB.identifier, Self.genericRGB.identifier:
            self.init(identifier: name, model: .rgb)
        case "kCGColorSpaceExtendedLinearSRGB":
            self.init(identifier: name, model: .rgb, extended: true, linear: true)
        case "kCGColorSpaceExtendedLinearGray":
            self.init(identifier: name, model: .monochrome, extended: true, linear: true)
        case Self.extendedSRGB:
            self.init(identifier: name, model: .rgb, extended: true)
        case Self.genericGrayGamma2_2, Self.deviceGray.identifier, Self.genericGray.identifier:
            self.init(identifier: name, model: .monochrome)
        case Self.extendedGray:
            self.init(identifier: name, model: .monochrome, extended: true)
        default:
            return nil
        }
    }

    public class var sRGB: CFString { "kCGColorSpaceSRGB" }
    public class var extendedSRGB: CFString { "kCGColorSpaceExtendedSRGB" }
    public class var genericGrayGamma2_2: CFString { "kCGColorSpaceGenericGrayGamma2_2" }
    public class var extendedGray: CFString { "kCGColorSpaceExtendedGray" }
    public var name: CFString? { identifier }
    public var numberOfComponents: Int { model == .rgb ? 3 : 1 }

    public static func == (lhs: CGColorSpace, rhs: CGColorSpace) -> Bool {
        lhs.identifier == rhs.identifier
    }

    public func hash(into hasher: inout Hasher) { hasher.combine(identifier) }
}

public func CGColorSpaceCreateDeviceRGB() -> CGColorSpace { CGColorSpace.deviceRGB }
public func CGColorSpaceCreateDeviceGray() -> CGColorSpace { CGColorSpace.deviceGray }

@frozen
public struct CGColorSpaceModel: RawRepresentable, Equatable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let unknown = Self(rawValue: -1)!
    public static let monochrome = Self(rawValue: 0)!
    public static let rgb = Self(rawValue: 1)!
    public static let cmyk = Self(rawValue: 2)!
    public static let lab = Self(rawValue: 3)!
    public static let deviceN = Self(rawValue: 4)!
    public static let indexed = Self(rawValue: 5)!
    public static let pattern = Self(rawValue: 6)!
    public static let XYZ = Self(rawValue: 7)!
}

@frozen
public struct CGColorRenderingIntent: RawRepresentable, Equatable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let defaultIntent = Self(rawValue: 0)!
    public static let absoluteColorimetric = Self(rawValue: 1)!
    public static let relativeColorimetric = Self(rawValue: 2)!
    public static let perceptual = Self(rawValue: 3)!
    public static let saturation = Self(rawValue: 4)!
}
