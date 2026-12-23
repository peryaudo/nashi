// SPDX-License-Identifier: Apache-2.0

// Raw values recorded by AccessibilityBasics/trait_constants.
@frozen public struct UIAccessibilityTraits: OptionSet, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt64
    public init(rawValue: UInt64) { self.rawValue = rawValue }

    public static var none: UIAccessibilityTraits { Self(rawValue: 0) }
    public static var button: UIAccessibilityTraits { Self(rawValue: 1) }
    public static var link: UIAccessibilityTraits { Self(rawValue: 2) }
    public static var image: UIAccessibilityTraits { Self(rawValue: 4) }
    public static var searchField: UIAccessibilityTraits { Self(rawValue: 1024) }
    public static var toggleButton: UIAccessibilityTraits { Self(rawValue: 9007199254740992) }
    public static var keyboardKey: UIAccessibilityTraits { Self(rawValue: 32) }
    public static var staticText: UIAccessibilityTraits { Self(rawValue: 64) }
    public static var header: UIAccessibilityTraits { Self(rawValue: 65536) }
    public static var tabBar: UIAccessibilityTraits { Self(rawValue: 32768) }
    public static var summaryElement: UIAccessibilityTraits { Self(rawValue: 128) }
    public static var selected: UIAccessibilityTraits { Self(rawValue: 8) }
    public static var notEnabled: UIAccessibilityTraits { Self(rawValue: 256) }
    public static var adjustable: UIAccessibilityTraits { Self(rawValue: 4096) }
    public static var allowsDirectInteraction: UIAccessibilityTraits { Self(rawValue: 8192) }
    public static var updatesFrequently: UIAccessibilityTraits { Self(rawValue: 512) }
    public static var causesPageTurn: UIAccessibilityTraits { Self(rawValue: 16384) }
    public static var playsSound: UIAccessibilityTraits { Self(rawValue: 16) }
    public static var startsMediaSession: UIAccessibilityTraits { Self(rawValue: 2048) }
    public static var supportsZoom: UIAccessibilityTraits { Self(rawValue: 70368744177664) }
}

// Bits no public constant names, read off the oracle's text fields (memo, "Search fields").
extension UIAccessibilityTraits {
    static var nashiTextEntry: Self { Self(rawValue: 1 << 18) }
    static var nashiEditing: Self { Self(rawValue: 1 << 21) }
}
