// SPDX-License-Identifier: Apache-2.0

// CGFloat is built into this module from ThirdParty/swift-corelibs-foundation.
import Swift

// Open raw-value types: docs/spec/CoreGraphics/Stroke.md U41.
@frozen
public struct CGLineCap: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let butt = Self(rawValue: 0)!
    public static let round = Self(rawValue: 1)!
    public static let square = Self(rawValue: 2)!
}

@frozen
public struct CGLineJoin: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let miter = Self(rawValue: 0)!
    public static let round = Self(rawValue: 1)!
    public static let bevel = Self(rawValue: 2)!
}
