// SPDX-License-Identifier: Apache-2.0

// Raw domains observed in the CGImage memo U1–U2.
@frozen
public struct CGImageByteOrderInfo: RawRepresentable, Hashable, Sendable, BitwiseCopyable, CaseIterable, CustomDebugStringConvertible {
    public let rawValue: UInt32
    public init?(rawValue: UInt32) { self.rawValue = rawValue }
    public static let orderDefault = Self(rawValue: 0)!
    public static let order16Little = Self(rawValue: 4096)!
    public static let order32Little = Self(rawValue: 8192)!
    public static let order16Big = Self(rawValue: 12288)!
    public static let order32Big = Self(rawValue: 16384)!
    public static let orderMask = Self(rawValue: 28672)!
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

@frozen
public struct CGImagePixelFormatInfo: RawRepresentable, Hashable, Sendable, BitwiseCopyable, CaseIterable, CustomDebugStringConvertible {
    public let rawValue: UInt32
    public init?(rawValue: UInt32) { self.rawValue = rawValue }
    public static let packed = Self(rawValue: 0)!
    public static let RGB555 = Self(rawValue: 65536)!
    public static let RGB565 = Self(rawValue: 131072)!
    public static let RGB101010 = Self(rawValue: 196608)!
    public static let RGBCIF10 = Self(rawValue: 262144)!
    public static let mask = Self(rawValue: 983040)!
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
