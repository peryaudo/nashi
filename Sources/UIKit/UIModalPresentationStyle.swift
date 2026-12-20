// SPDX-License-Identifier: Apache-2.0

// docs/spec/UIKit/UIViewController.md, "Declarations" and P1. The raw values are the oracle's.

internal import NashiRuntime

@frozen
public struct UIModalPresentationStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let automatic = Self(rawValue: -2)!
    public static let none = Self(rawValue: -1)!
    public static let fullScreen = Self(rawValue: 0)!
    public static let pageSheet = Self(rawValue: 1)!
    public static let formSheet = Self(rawValue: 2)!
    public static let currentContext = Self(rawValue: 3)!
    public static let custom = Self(rawValue: 4)!
    public static let overFullScreen = Self(rawValue: 5)!
    public static let overCurrentContext = Self(rawValue: 6)!
    public static let popover = Self(rawValue: 7)!

    public init?(rawValue: Int) { self.rawValue = rawValue }
    public let rawValue: Int
}
