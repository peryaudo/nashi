// SPDX-License-Identifier: Apache-2.0

// Solid colors and their color spaces (docs/spec/CoreGraphics/CGColor.md).
import NashiRuntime

public final class CGColor: @unchecked Sendable {
    public init?(colorSpace space: CGColorSpace, components: UnsafePointer<CGFloat>) {
        nashiUnimplemented("CGColor.init(colorSpace:components:)")
    }

    public init(gray: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGColor.init(gray:alpha:)")
    }

    public init(genericGrayGamma2_2Gray gray: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGColor.init(genericGrayGamma2_2Gray:alpha:)")
    }

    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGColor.init(red:green:blue:alpha:)")
    }

    public init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGColor.init(srgbRed:green:blue:alpha:)")
    }

    public class var black: CGColor {
        nashiUnimplemented("CGColor.black")
    }

    public class var white: CGColor {
        nashiUnimplemented("CGColor.white")
    }

    public class var clear: CGColor {
        nashiUnimplemented("CGColor.clear")
    }

    public var alpha: CGFloat {
        nashiUnimplemented("CGColor.alpha")
    }

    public var colorSpace: CGColorSpace? {
        nashiUnimplemented("CGColor.colorSpace")
    }

    public var components: [CGFloat]? {
        nashiUnimplemented("CGColor.components")
    }

    public var numberOfComponents: Int {
        nashiUnimplemented("CGColor.numberOfComponents")
    }

    public func copy() -> CGColor? {
        nashiUnimplemented("CGColor.copy()")
    }

    public func copy(alpha: CGFloat) -> CGColor? {
        nashiUnimplemented("CGColor.copy(alpha:)")
    }

    public func converted(
        to _: CGColorSpace, intent: CGColorRenderingIntent, options: CFDictionary?
    ) -> CGColor? {
        nashiUnimplemented("CGColor.converted(to:intent:options:)")
    }
}

extension CGColor: Equatable {
    public static func == (lhs: CGColor, rhs: CGColor) -> Bool {
        nashiUnimplemented("CGColor.==(_:_:)")
    }
}

extension CGColor: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGColor.hash(into:)")
    }
}

public final class CGColorSpace: @unchecked Sendable {
    public init?(name: CFString) {
        nashiUnimplemented("CGColorSpace.init(name:)")
    }

    public class var sRGB: CFString {
        nashiUnimplemented("CGColorSpace.sRGB")
    }

    public class var extendedSRGB: CFString {
        nashiUnimplemented("CGColorSpace.extendedSRGB")
    }

    public class var genericGrayGamma2_2: CFString {
        nashiUnimplemented("CGColorSpace.genericGrayGamma2_2")
    }

    public class var extendedGray: CFString {
        nashiUnimplemented("CGColorSpace.extendedGray")
    }

    public var name: CFString? {
        nashiUnimplemented("CGColorSpace.name")
    }

    public var model: CGColorSpaceModel {
        nashiUnimplemented("CGColorSpace.model")
    }

    public var numberOfComponents: Int {
        nashiUnimplemented("CGColorSpace.numberOfComponents")
    }
}

extension CGColorSpace: Equatable {
    public static func == (lhs: CGColorSpace, rhs: CGColorSpace) -> Bool {
        nashiUnimplemented("CGColorSpace.==(_:_:)")
    }
}

extension CGColorSpace: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGColorSpace.hash(into:)")
    }
}

public func CGColorSpaceCreateDeviceRGB() -> CGColorSpace {
    nashiUnimplemented("CGColorSpaceCreateDeviceRGB()")
}

public func CGColorSpaceCreateDeviceGray() -> CGColorSpace {
    nashiUnimplemented("CGColorSpaceCreateDeviceGray()")
}

public enum CGColorSpaceModel: Equatable, Hashable, Sendable, BitwiseCopyable {
    case unknown
    case monochrome
    case rgb
    case cmyk
    case lab
    case deviceN
    case indexed
    case pattern
    case XYZ
}

extension CGColorSpaceModel: RawRepresentable {
    public init?(rawValue: Int32) {
        nashiUnimplemented("CGColorSpaceModel.init(rawValue:)")
    }

    public var rawValue: Int32 {
        nashiUnimplemented("CGColorSpaceModel.rawValue")
    }
}

public enum CGColorRenderingIntent: Equatable, Hashable, Sendable, BitwiseCopyable {
    case defaultIntent
    case absoluteColorimetric
    case relativeColorimetric
    case perceptual
    case saturation
}

extension CGColorRenderingIntent: RawRepresentable {
    public init?(rawValue: Int32) {
        nashiUnimplemented("CGColorRenderingIntent.init(rawValue:)")
    }

    public var rawValue: Int32 {
        nashiUnimplemented("CGColorRenderingIntent.rawValue")
    }
}
