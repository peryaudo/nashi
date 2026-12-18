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

    private static func linear(_ value: Double) -> Double {
        let magnitude = abs(value)
        let result = magnitude <= 0.04045 ? magnitude / 12.92 : pow((magnitude + 0.055) / 1.055, 2.4)
        return copysign(result, value)
    }

    private static func encoded(_ value: Double) -> Double {
        let magnitude = abs(value)
        let result = magnitude <= 0.0031308 ? 12.92 * magnitude : 1.055 * pow(magnitude, 1 / 2.4) - 0.055
        return copysign(result, value)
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
        var components = Array(values.dropLast())
        let sourceGray = space.model == .monochrome
        let destinationGray = destination.model == .monochrome
        if space == CGColorSpace.genericGray || space == CGColorSpace.genericRGB {
            components = components.map {
                let linear = powf(Float($0), 1.8)
                let encoded: Float = linear <= 0.0031308
                    ? 12.92 * linear
                    : 1.055 * powf(linear, 1 / 2.4) - 0.055
                return linear >= 1 ? 1 : CGFloat(encoded)
            }
        }
        if sourceGray && !destinationGray {
            components = Array(repeating: components[0], count: 3)
        } else if !sourceGray && destinationGray {
            let linear = components.map { Self.linear(Double($0)) }
            components = [CGFloat(Self.encoded(0.222495217 * linear[0] + 0.716895125 * linear[1] + 0.060609758 * linear[2]))]
        }
        if sourceGray != destinationGray || space.extended != destination.extended ||
            space == CGColorSpace.genericRGB || space == CGColorSpace.genericGray {
            components = components.map { CGFloat(Float($0)) }
        }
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
    public let model: CGColorSpaceModel

    private init(identifier: String, model: CGColorSpaceModel, extended: Bool = false) {
        self.identifier = identifier
        self.model = model
        self.extended = extended
    }

    fileprivate static let deviceRGB = CGColorSpace(identifier: "kCGColorSpaceDeviceRGB", model: .rgb)
    fileprivate static let deviceGray = CGColorSpace(identifier: "kCGColorSpaceDeviceGray", model: .monochrome)
    fileprivate static let genericRGB = CGColorSpace(identifier: "kCGColorSpaceGenericRGB", model: .rgb)
    fileprivate static let genericGray = CGColorSpace(identifier: "kCGColorSpaceGenericGray", model: .monochrome)

    public convenience init?(name: CFString) {
        switch name {
        case Self.sRGB, Self.deviceRGB.identifier, Self.genericRGB.identifier:
            self.init(identifier: name, model: .rgb)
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
