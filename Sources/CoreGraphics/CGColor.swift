// SPDX-License-Identifier: Apache-2.0

// Solid colors and their color spaces (docs/spec/CoreGraphics/CGColor.md).
import Glibc

private final class ColorStorage {
    let space: CGColorSpace
    let values: [CGFloat]

    init(space: CGColorSpace, values: [CGFloat]) {
        self.space = space
        self.values = values
    }
}

extension CGColor: @unchecked Sendable, Hashable {
    private var storage: ColorStorage { unsafeBitCast(self, to: ColorStorage.self) }
    private var space: CGColorSpace { storage.space }
    private var values: [CGFloat] { storage.values }

    private static func clamp(_ value: CGFloat) -> CGFloat {
        if value < 0 { return 0 }
        if value > 1 { return 1 }
        return value
    }

    fileprivate static func make(space: CGColorSpace, values: [CGFloat], clamp: Bool = true) -> CGColor {
        let components = clamp ? values.enumerated().map { index, value in
            space.extended && index < space.numberOfComponents ? value : Self.clamp(value)
        } : values
        return unsafeBitCast(ColorStorage(space: space, values: components), to: CGColor.self)
    }

    public var alpha: CGFloat { values[values.count - 1] }
    public var colorSpace: CGColorSpace? { space }
    public var components: [CGFloat]? { values }
    public var numberOfComponents: Int { values.count }

    public func copy() -> CGColor? { self }

    public func copy(alpha: CGFloat) -> CGColor? {
        if alpha == self.alpha { return self }
        return CGColor.make(space: space, values: Array(values.dropLast()) + [alpha], clamp: false)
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
            return CGColor.make(space: destination, values: values, clamp: false)
        }

        if sourceGray && sourceGeneric && !destinationGeneric && !destination.linear {
            let value = CGFloat(Self.convertedGenericGray(input[0]))
            let components = Array(repeating: value, count: destination.numberOfComponents)
            return CGColor.make(space: destination, values: components + [alpha], clamp: false)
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
        return CGColor.make(space: destination, values: components + [alpha], clamp: false)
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

// A protocol extension can assign self for an imported reference type, as in
// Foundation's SharedInstanceInitializable. Hashable is an existing public conformance.
extension Hashable where Self == CGColor {
    public init?(colorSpace space: CGColorSpace, components: UnsafePointer<CGFloat>) {
        self = CGColor.make(space: space, values: Array(UnsafeBufferPointer(start: components, count: space.numberOfComponents + 1)))
    }

    public init(gray: CGFloat, alpha: CGFloat) {
        self = CGColor.make(space: CGColorSpace.genericGray, values: [gray, alpha])
    }

    public init(genericGrayGamma2_2Gray gray: CGFloat, alpha: CGFloat) {
        self = CGColor.make(space: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!, values: [gray, alpha])
    }

    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        self = CGColor.make(space: CGColorSpace.genericRGB, values: [red, green, blue, alpha])
    }

    public init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        self = CGColor.make(space: CGColorSpace(name: CGColorSpace.sRGB)!, values: [red, green, blue, alpha])
    }
}

private final class ColorSpaceStorage {
    let identifier: String
    let extended: Bool
    let linear: Bool
    let model: CGColorSpaceModel

    init(identifier: String, model: CGColorSpaceModel, extended: Bool, linear: Bool) {
        self.identifier = identifier
        self.model = model
        self.extended = extended
        self.linear = linear
    }
}

extension CGColorSpace: @unchecked Sendable, Hashable {
    private var storage: ColorSpaceStorage { unsafeBitCast(self, to: ColorSpaceStorage.self) }
    private var identifier: String { storage.identifier }
    fileprivate var extended: Bool { storage.extended }
    fileprivate var linear: Bool { storage.linear }
    public var model: CGColorSpaceModel { storage.model }

    private static func make(identifier: String, model: CGColorSpaceModel, extended: Bool = false, linear: Bool = false) -> CGColorSpace {
        unsafeBitCast(ColorSpaceStorage(identifier: identifier, model: model, extended: extended, linear: linear), to: CGColorSpace.self)
    }

    fileprivate static let deviceRGB = make(identifier: "kCGColorSpaceDeviceRGB", model: .rgb)
    fileprivate static let deviceGray = make(identifier: "kCGColorSpaceDeviceGray", model: .monochrome)
    fileprivate static let genericRGB = make(identifier: "kCGColorSpaceGenericRGB", model: .rgb)
    fileprivate static let genericGray = make(identifier: "kCGColorSpaceGenericGray", model: .monochrome)

    // The oracle’s U6–U11 observations establish identity on repeated creation of the original six spaces.
    fileprivate static let namedSpaces: [CFString: CGColorSpace] = {
        let spaces = [deviceRGB, deviceGray, genericRGB, genericGray,
                      make(identifier: sRGB, model: .rgb),
                      make(identifier: extendedSRGB, model: .rgb, extended: true),
                      make(identifier: genericGrayGamma2_2, model: .monochrome),
                      make(identifier: extendedGray, model: .monochrome, extended: true),
                      make(identifier: "kCGColorSpaceExtendedLinearSRGB", model: .rgb, extended: true, linear: true),
                      make(identifier: "kCGColorSpaceExtendedLinearGray", model: .monochrome, extended: true, linear: true)]
        return Dictionary(uniqueKeysWithValues: spaces.map { ($0.identifier, $0) })
    }()

    public static let sRGB: CFString = "kCGColorSpaceSRGB"
    public static let extendedSRGB: CFString = "kCGColorSpaceExtendedSRGB"
    public static let genericGrayGamma2_2: CFString = "kCGColorSpaceGenericGrayGamma2_2"
    public static let extendedGray: CFString = "kCGColorSpaceExtendedGray"
    public var name: CFString? { identifier }
    public var numberOfComponents: Int { model == .rgb ? 3 : 1 }

    public static func == (lhs: CGColorSpace, rhs: CGColorSpace) -> Bool {
        lhs.identifier == rhs.identifier
    }

    public func hash(into hasher: inout Hasher) { hasher.combine(identifier) }
}

extension Hashable where Self == CGColorSpace {
    public init?(name: CFString) {
        guard let space = CGColorSpace.namedSpaces[name] else { return nil }
        self = space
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
