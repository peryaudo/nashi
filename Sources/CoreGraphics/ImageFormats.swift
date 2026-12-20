// SPDX-License-Identifier: Apache-2.0

// Raw domains observed in the CGImage memo U1–U2.
extension CGImageByteOrderInfo: RawRepresentable, CaseIterable, CustomDebugStringConvertible {
    public init?(rawValue: UInt32) { self = unsafeBitCast(rawValue, to: Self.self) }
    public static var allCases: [Self] { [.orderDefault, .order16Little, .order32Little, .order16Big, .order32Big] }
    public var debugDescription: String {
        switch self {
        case .orderDefault: return "orderDefault"
        case .order16Little: return "order16Little"
        case .order32Little: return "order32Little"
        case .order16Big: return "order16Big"
        case .order32Big: return "order32Big"
        default: return "init(rawValue: \(rawValue))"
        }
    }
}

extension CGImagePixelFormatInfo: RawRepresentable, CaseIterable, CustomDebugStringConvertible {
    public init?(rawValue: UInt32) { self = unsafeBitCast(rawValue, to: Self.self) }
    public static var allCases: [Self] { [.packed, .RGB555, .RGB565, .RGB101010, .RGBCIF10] }
    public var debugDescription: String {
        switch self {
        case .packed: return "packed"
        case .RGB555: return "RGB555"
        case .RGB565: return "RGB565"
        case .RGB101010: return "RGB101010"
        case .RGBCIF10: return "RGBCIF10"
        default: return "init(rawValue: \(rawValue))"
        }
    }
}

public let kCGBitmapByteOrder16Host = CGBitmapInfo.byteOrder16Little
public let kCGBitmapByteOrder32Host = CGBitmapInfo.byteOrder32Little
