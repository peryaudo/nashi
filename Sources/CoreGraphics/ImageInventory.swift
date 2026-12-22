// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/CGImageInventory.md.
internal import NashiRuntime

public enum CGImageComponentInfo: RawRepresentable, Hashable, Sendable, BitwiseCopyable,
    CaseIterable, CustomDebugStringConvertible {
    case integer
    case float

    public init?(rawValue: UInt32) { nashiUnimplemented("CGImageComponentInfo.init(rawValue:)") }
    public var rawValue: UInt32 { nashiUnimplemented("CGImageComponentInfo.rawValue") }
    public static var allCases: [Self] { nashiUnimplemented("CGImageComponentInfo.allCases") }
    public var debugDescription: String { nashiUnimplemented("CGImageComponentInfo.debugDescription") }

    // Written out so that comparing and hashing the cases never reads rawValue.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.integer, .integer), (.float, .float): true
        default: false
        }
    }
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .integer: hasher.combine(false)
        case .float: hasher.combine(true)
        }
    }
}

extension CGImageByteOrderInfo {
    // Both of Nashi's architectures are little-endian, as the recorded host constants are
    // (CGImage memo U1, bitmap_constants).
    public static var order16Host: CGImageByteOrderInfo { .order16Little }
    public static var order32Host: CGImageByteOrderInfo { .order32Little }
}

extension CGBitmapInfo {
    // OptionSet's empty set, which the initializers from parts would otherwise capture.
    public init() { self.init(rawValue: 0) }
    public init(alpha: CGImageAlphaInfo = .none, component: CGImageComponentInfo = .integer,
                byteOrder: CGImageByteOrderInfo = .orderDefault) {
        nashiUnimplemented("CGBitmapInfo.init(alpha:component:byteOrder:)")
    }
    public init(alpha: CGImageAlphaInfo = .none, component: CGImageComponentInfo = .integer,
                byteOrder: CGImageByteOrderInfo = .orderDefault, pixelFormat: CGImagePixelFormatInfo = .packed) {
        nashiUnimplemented("CGBitmapInfo.init(alpha:component:byteOrder:pixelFormat:)")
    }
    public var alpha: CGImageAlphaInfo {
        get { nashiUnimplemented("CGBitmapInfo.alpha") }
        set { nashiUnimplemented("CGBitmapInfo.alpha") }
    }
    public var component: CGImageComponentInfo {
        get { nashiUnimplemented("CGBitmapInfo.component") }
        set { nashiUnimplemented("CGBitmapInfo.component") }
    }
    public var byteOrder: CGImageByteOrderInfo {
        get { nashiUnimplemented("CGBitmapInfo.byteOrder") }
        set { nashiUnimplemented("CGBitmapInfo.byteOrder") }
    }
    public var pixelFormat: CGImagePixelFormatInfo {
        get { nashiUnimplemented("CGBitmapInfo.pixelFormat") }
        set { nashiUnimplemented("CGBitmapInfo.pixelFormat") }
    }
}

extension CGImage {
    // The number CFGetTypeID answers for it (docs/spec/CoreFoundation/Basics.md).
    public class var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGImage.self)) }

    public convenience init?(jpegDataProviderSource source: CGDataProvider, decode: UnsafePointer<CGFloat>?,
                             shouldInterpolate: Bool, intent: CGColorRenderingIntent) {
        nashiUnimplemented("CGImage.init(jpegDataProviderSource:decode:shouldInterpolate:intent:)")
    }
    public convenience init?(pngDataProviderSource source: CGDataProvider, decode: UnsafePointer<CGFloat>?,
                             shouldInterpolate: Bool, intent: CGColorRenderingIntent) {
        nashiUnimplemented("CGImage.init(pngDataProviderSource:decode:shouldInterpolate:intent:)")
    }
    public convenience init?(headroom: Float, width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int,
                             bytesPerRow: Int, space: CGColorSpace, bitmapInfo: CGBitmapInfo,
                             provider: CGDataProvider, decode: UnsafePointer<CGFloat>?,
                             shouldInterpolate: Bool, intent: CGColorRenderingIntent) {
        nashiUnimplemented("CGImage.init(headroom:width:height:bitsPerComponent:bitsPerPixel:bytesPerRow:space:bitmapInfo:provider:decode:shouldInterpolate:intent:)")
    }

    public func masking(_ mask: CGImage) -> CGImage? { nashiUnimplemented("CGImage.masking(_:)") }
    public func copy(maskingColorComponents components: [CGFloat]) -> CGImage? {
        nashiUnimplemented("CGImage.copy(maskingColorComponents:)")
    }
    public func copy(contentAverageLightLevel avll: Float) -> CGImage? {
        nashiUnimplemented("CGImage.copy(contentAverageLightLevel:)")
    }
    public func copyWithCalculatedHDRStats() -> CGImage? { nashiUnimplemented("CGImage.copyWithCalculatedHDRStats()") }

    public var contentHeadroom: Float { nashiUnimplemented("CGImage.contentHeadroom") }
    public var calculatedContentHeadroom: Float { nashiUnimplemented("CGImage.calculatedContentHeadroom") }
    public var contentAverageLightLevel: Float { nashiUnimplemented("CGImage.contentAverageLightLevel") }
    public var calculatedContentAverageLightLevel: Float {
        nashiUnimplemented("CGImage.calculatedContentAverageLightLevel")
    }
    public var shouldToneMap: Bool { nashiUnimplemented("CGImage.shouldToneMap") }
    public var containsImageSpecificToneMappingMetadata: Bool {
        nashiUnimplemented("CGImage.containsImageSpecificToneMappingMetadata")
    }
}

extension CGDataProvider {
    // The number CFGetTypeID answers for it (docs/spec/CoreFoundation/Basics.md).
    public class var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGDataProvider.self)) }
}
