// SPDX-License-Identifier: Apache-2.0

// API declarations from docs/spec/CoreGraphics/BitmapContext.md.
internal import NashiRuntime

public final class CGContext: Hashable {
    public init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                 bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace,
                 bitmapInfo: UInt32) {
        nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)")
    }

    public static func == (lhs: CGContext, rhs: CGContext) -> Bool { nashiUnimplemented("CGContext.==") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("CGContext.hash(into:)") }

    public var data: UnsafeMutableRawPointer? { nashiUnimplemented("CGContext.data") }
    public var width: Int { nashiUnimplemented("CGContext.width") }
    public var height: Int { nashiUnimplemented("CGContext.height") }
    public var bitsPerComponent: Int { nashiUnimplemented("CGContext.bitsPerComponent") }
    public var bitsPerPixel: Int { nashiUnimplemented("CGContext.bitsPerPixel") }
    public var bytesPerRow: Int { nashiUnimplemented("CGContext.bytesPerRow") }
    public var colorSpace: CGColorSpace? { nashiUnimplemented("CGContext.colorSpace") }
    public var bitmapInfo: CGBitmapInfo { nashiUnimplemented("CGContext.bitmapInfo") }
    public var alphaInfo: CGImageAlphaInfo { nashiUnimplemented("CGContext.alphaInfo") }
    public var ctm: CGAffineTransform { nashiUnimplemented("CGContext.ctm") }
    public var boundingBoxOfClipPath: CGRect { nashiUnimplemented("CGContext.boundingBoxOfClipPath") }
    public var isPathEmpty: Bool { nashiUnimplemented("CGContext.isPathEmpty") }

    public func setFillColor(_ color: CGColor) { nashiUnimplemented("CGContext.setFillColor(_:)") }
    public func setFillColor(gray: CGFloat, alpha: CGFloat) { nashiUnimplemented("CGContext.setFillColor(gray:alpha:)") }
    public func setFillColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGContext.setFillColor(red:green:blue:alpha:)")
    }
    public func setAlpha(_ alpha: CGFloat) { nashiUnimplemented("CGContext.setAlpha(_:)") }
    public func setBlendMode(_ mode: CGBlendMode) { nashiUnimplemented("CGContext.setBlendMode(_:)") }
    public func fill(_ rect: CGRect) { nashiUnimplemented("CGContext.fill(_:)") }
    public func fill(_ rects: [CGRect]) { nashiUnimplemented("CGContext.fill(_:)") }
    public func clear(_ rect: CGRect) { nashiUnimplemented("CGContext.clear(_:)") }
    public func fillEllipse(in rect: CGRect) { nashiUnimplemented("CGContext.fillEllipse(in:)") }
    public func saveGState() { nashiUnimplemented("CGContext.saveGState()") }
    public func restoreGState() { nashiUnimplemented("CGContext.restoreGState()") }
    public func translateBy(x tx: CGFloat, y ty: CGFloat) { nashiUnimplemented("CGContext.translateBy(x:y:)") }
    public func scaleBy(x sx: CGFloat, y sy: CGFloat) { nashiUnimplemented("CGContext.scaleBy(x:y:)") }
    public func rotate(by angle: CGFloat) { nashiUnimplemented("CGContext.rotate(by:)") }
    public func concatenate(_ transform: CGAffineTransform) { nashiUnimplemented("CGContext.concatenate(_:)") }
    public func clip(to rect: CGRect) { nashiUnimplemented("CGContext.clip(to:)") }
    public func clip(to rects: [CGRect]) { nashiUnimplemented("CGContext.clip(to:)") }
    public func clip(using rule: CGPathFillRule = .winding) { nashiUnimplemented("CGContext.clip(using:)") }
    public func resetClip() { nashiUnimplemented("CGContext.resetClip()") }
    public func beginPath() { nashiUnimplemented("CGContext.beginPath()") }
    public func move(to point: CGPoint) { nashiUnimplemented("CGContext.move(to:)") }
    public func addLine(to point: CGPoint) { nashiUnimplemented("CGContext.addLine(to:)") }
    public func addRect(_ rect: CGRect) { nashiUnimplemented("CGContext.addRect(_:)") }
    public func addEllipse(in rect: CGRect) { nashiUnimplemented("CGContext.addEllipse(in:)") }
    public func addPath(_ path: CGPath) { nashiUnimplemented("CGContext.addPath(_:)") }
    public func closePath() { nashiUnimplemented("CGContext.closePath()") }
    public func fillPath(using rule: CGPathFillRule = .winding) { nashiUnimplemented("CGContext.fillPath(using:)") }
}

public class CGPath: Hashable {
    // Internal superclass initializer for the mutable subclass.
    fileprivate init() {}

    public init(rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        nashiUnimplemented("CGPath.init(rect:transform:)")
    }
    public init(ellipseIn rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        nashiUnimplemented("CGPath.init(ellipseIn:transform:)")
    }
    public init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                transform: UnsafePointer<CGAffineTransform>?) {
        nashiUnimplemented("CGPath.init(roundedRect:cornerWidth:cornerHeight:transform:)")
    }

    public static func == (lhs: CGPath, rhs: CGPath) -> Bool { nashiUnimplemented("CGPath.==") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("CGPath.hash(into:)") }
}

public final class CGMutablePath: CGPath {
    public override init() { nashiUnimplemented("CGMutablePath.init()") }
    public func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        nashiUnimplemented("CGMutablePath.addRect(_:transform:)")
    }
    public func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        nashiUnimplemented("CGMutablePath.addEllipse(in:transform:)")
    }
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                               transform: CGAffineTransform = .identity) {
        nashiUnimplemented("CGMutablePath.addRoundedRect(in:cornerWidth:cornerHeight:transform:)")
    }
}

// Raw values from BitmapContext/enum_values (spec memo U6).
public enum CGPathFillRule: Int {
    case winding = 0
    case evenOdd = 1
}

@frozen
public struct CGBlendMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let normal = Self(rawValue: 0)!
    public static let copy = Self(rawValue: 17)!
}

@frozen
public struct CGImageAlphaInfo: RawRepresentable, Hashable, Sendable, BitwiseCopyable,
    CaseIterable, CustomDebugStringConvertible {
    public let rawValue: UInt32
    public init?(rawValue: UInt32) { self.rawValue = rawValue }

    public static let premultipliedLast = Self(rawValue: 1)!
    public static let premultipliedFirst = Self(rawValue: 2)!
    public static let last = Self(rawValue: 3)!
    public static let noneSkipLast = Self(rawValue: 5)!

    // The complete ordered domain is recorded by alpha_case_collection (memo U6).
    public static var allCases: [Self] { (UInt32(0)...7).map { Self(rawValue: $0)! } }
    public var debugDescription: String { nashiUnimplemented("CGImageAlphaInfo.debugDescription") }
}

@frozen
public struct CGBitmapInfo: OptionSet, Sendable, BitwiseCopyable,
    CustomDebugStringConvertible, CustomReflectable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static let byteOrder32Big = Self(rawValue: 16384)
    public var debugDescription: String { nashiUnimplemented("CGBitmapInfo.debugDescription") }
    public var customMirror: Mirror { nashiUnimplemented("CGBitmapInfo.customMirror") }
}
