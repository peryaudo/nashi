// SPDX-License-Identifier: Apache-2.0

// docs/spec/UIKit/AccessibilityBasics.md, "Declarations". No page gives the raw values.

internal import NashiRuntime

public struct UIAccessibilityTraits: OptionSet, Hashable, Sendable, BitwiseCopyable {
    public var rawValue: UInt64 { nashiUnimplemented("UIAccessibilityTraits.rawValue") }
    public init(rawValue: UInt64) { nashiUnimplemented("UIAccessibilityTraits.init(rawValue:)") }

    public static var none: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.none") }
    public static var button: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.button") }
    public static var link: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.link") }
    public static var image: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.image") }
    public static var searchField: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.searchField") }
    public static var toggleButton: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.toggleButton") }
    public static var keyboardKey: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.keyboardKey") }
    public static var staticText: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.staticText") }
    public static var header: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.header") }
    public static var tabBar: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.tabBar") }
    public static var summaryElement: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.summaryElement") }
    public static var selected: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.selected") }
    public static var notEnabled: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.notEnabled") }
    public static var adjustable: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.adjustable") }
    public static var allowsDirectInteraction: UIAccessibilityTraits {
        nashiUnimplemented("UIAccessibilityTraits.allowsDirectInteraction")
    }
    public static var updatesFrequently: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.updatesFrequently") }
    public static var causesPageTurn: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.causesPageTurn") }
    public static var playsSound: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.playsSound") }
    public static var startsMediaSession: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.startsMediaSession") }
    public static var supportsZoom: UIAccessibilityTraits { nashiUnimplemented("UIAccessibilityTraits.supportsZoom") }
}
