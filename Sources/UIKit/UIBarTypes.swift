// SPDX-License-Identifier: Apache-2.0
// The types that members of the navigation classes name, declared after docs/spec/UIKit/UINavigationController.md
// and unimplemented. What is left out is in docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
internal import NashiRuntime

@frozen public enum UIBarMetrics: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case `default`, compact, defaultPrompt, compactPrompt

    public static var landscapePhone: UIBarMetrics { nashiUnimplemented("UIBarMetrics.landscapePhone") }
    public static var landscapePhonePrompt: UIBarMetrics { nashiUnimplemented("UIBarMetrics.landscapePhonePrompt") }
    public init?(rawValue: Int) { nashiUnimplemented("UIBarMetrics.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIBarMetrics.rawValue") }
}

@frozen public enum UIBarPosition: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case any, bottom, top, topAttached

    public init?(rawValue: Int) { nashiUnimplemented("UIBarPosition.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIBarPosition.rawValue") }
}

@frozen public enum UIBarStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case `default`, black, blackTranslucent

    public static var blackOpaque: UIBarStyle { nashiUnimplemented("UIBarStyle.blackOpaque") }
    public init?(rawValue: Int) { nashiUnimplemented("UIBarStyle.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIBarStyle.rawValue") }
}

@frozen public enum UIBehavioralStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case automatic, pad, mac

    public init?(rawValue: UInt) { nashiUnimplemented("UIBehavioralStyle.init(rawValue:)") }
    public var rawValue: UInt { nashiUnimplemented("UIBehavioralStyle.rawValue") }
}

@MainActor
@objc(UIBarButtonItem)
open class UIBarButtonItem: NSObject {
    @MainActor @preconcurrency public override init() { nashiUnimplemented("UIBarButtonItem.init()") }
}

@MainActor
@objc(UIBarButtonItemGroup)
open class UIBarButtonItemGroup: NSObject {
    @MainActor @preconcurrency public init(barButtonItems: [UIBarButtonItem], representativeItem: UIBarButtonItem?) {
        nashiUnimplemented("UIBarButtonItemGroup.init(barButtonItems:representativeItem:)")
    }
}

@MainActor
@objc(UINavigationBarAppearance)
open class UINavigationBarAppearance: NSObject {
    @MainActor @preconcurrency public override init() { nashiUnimplemented("UINavigationBarAppearance.init()") }
}
