// SPDX-License-Identifier: Apache-2.0

// The accessibility members of NSObject and the UIAccessibility namespace
// (docs/spec/UIKit/ObjectAccessibility.md).
import Foundation
import CoreGraphics
import QuartzCore
internal import ObjectiveC
internal import NashiRuntime

// docs/spec/UIKit/ObjectAccessibility.md: what an object was given reads back, and one that was
// given nothing reads false, nil, no trait, a zero frame and, unless it is an array, no list.
private final class AccessibilityWrites {
    var isElement: Bool?
    var label: String??
    var value: String?
    var hint: String?
    var traits: UIAccessibilityTraits?
    var frame = CGRect.zero
    var elements: [Any]?
}

private nonisolated(unsafe) var accessibilityWritesKey: UInt8 = 0

extension NSObject {
    private var accessibilityWrites: AccessibilityWrites? {
        objc_getAssociatedObject(self, &accessibilityWritesKey) as? AccessibilityWrites
    }
    private func writeAccessibility(_ write: (AccessibilityWrites) -> Void) {
        let writes = accessibilityWrites ?? AccessibilityWrites()
        objc_setAssociatedObject(self, &accessibilityWritesKey, writes, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        write(writes)
    }
    // As a view does, a bar button item reads the defaults of its class only while a session serves it
    // (docs/spec/UIKit/ObjectAccessibility.md, "Bar button items").
    @MainActor private var servedBarButtonItem: UIBarButtonItem? {
        UIView.servesAccessibility ? self as? UIBarButtonItem : nil
    }
    @objc @MainActor open var isAccessibilityElement: Bool {
        get { accessibilityWrites?.isElement ?? (servedBarButtonItem != nil) }
        set { writeAccessibility { $0.isElement = newValue } }
    }
    @objc @MainActor open var accessibilityLabel: String? {
        get {
            if let written = accessibilityWrites?.label { return written }
            return servedBarButtonItem?.sessionAccessibilityLabel
        }
        set { writeAccessibility { $0.label = .some(newValue) } }
    }
    @objc @MainActor open var accessibilityValue: String? {
        get { accessibilityWrites?.value }
        set { writeAccessibility { $0.value = newValue } }
    }
    @objc @MainActor open var accessibilityHint: String? {
        get { accessibilityWrites?.hint }
        set { writeAccessibility { $0.hint = newValue } }
    }
    @objc @MainActor open var accessibilityTraits: UIAccessibilityTraits {
        get { accessibilityWrites?.traits ?? (servedBarButtonItem == nil ? .none : .button) }
        set { writeAccessibility { $0.traits = newValue } }
    }
    @objc @MainActor open var accessibilityFrame: CGRect {
        // A layer reads a zero frame whatever it was given (memo, U23).
        get { self is CALayer ? .zero : accessibilityWrites?.frame ?? .zero }
        set { writeAccessibility { $0.frame = newValue } }
    }
    @objc @MainActor open var accessibilityElements: [Any]? {
        // An array that was given no list reads its own objects (memo, U20).
        get { accessibilityWrites?.elements ?? (self as? NSArray).map { $0.map { $0 } } }
        set { writeAccessibility { $0.elements = newValue } }
    }
    // docs/spec/UIKit/ObjectAccessibility.md, U7: the inherited method activates nothing.
    @objc @MainActor open func accessibilityActivate() -> Bool { false }
}

/// The `@objc` members of `NSObject` need a type that bridges.
extension UIAccessibilityTraits: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber
    public func _bridgeToObjectiveC() -> NSNumber { NSNumber(value: rawValue) }
    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) {
        result = Self(rawValue: source.uint64Value)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) -> Bool {
        result = Self(rawValue: source.uint64Value)
        return true
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Self {
        Self(rawValue: source?.uint64Value ?? 0)
    }
}

@frozen public struct UIAccessibility: BitwiseCopyable {
    @frozen public struct Notification: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public let rawValue: UInt32
        public static var announcement: UIAccessibility.Notification { Self(rawValue: 1008) }
        public static var layoutChanged: UIAccessibility.Notification { Self(rawValue: 1001) }
        public static var screenChanged: UIAccessibility.Notification { Self(rawValue: 1000) }
        public static var pageScrolled: UIAccessibility.Notification { Self(rawValue: 1009) }
        public static var pauseAssistiveTechnology: UIAccessibility.Notification { Self(rawValue: 1033) }
        public static var resumeAssistiveTechnology: UIAccessibility.Notification { Self(rawValue: 1034) }
    }

    @frozen public struct HearingDeviceEar: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public let rawValue: UInt
        public static var left: UIAccessibility.HearingDeviceEar { Self(rawValue: 2) }
        public static var right: UIAccessibility.HearingDeviceEar { Self(rawValue: 4) }
        public static var both: UIAccessibility.HearingDeviceEar { [.left, .right] }
    }

    // With no assistive technology a notification has no effect on the app that posts it. To pause or
    // resume one takes its identifier, and none is declared (memo, "Ended the process").
    @MainActor public static func post(notification: UIAccessibility.Notification, argument: Any?) {
        if notification == .pauseAssistiveTechnology || notification == .resumeAssistiveTechnology {
            nashiUnimplemented("UIAccessibility.post(notification:argument:) of an assistive technology")
        }
    }

    // The settings of the oracle's simulator as it is configured; nothing on the target changes one.
    @MainActor public static var hearingDevicePairedEar: UIAccessibility.HearingDeviceEar {
        [] // docs/spec/UIKit/ObjectAccessibility.md, U11
    }
    @available(iOS, introduced: 14.0, deprecated: 26.1)
    @MainActor public static var buttonShapesEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isVoiceOverRunning: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isSwitchControlRunning: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isAssistiveTouchRunning: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isVideoAutoplayEnabled: Bool { true } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isBoldTextEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isClosedCaptioningEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var prefersCrossFadeTransitions: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var shouldDifferentiateWithoutColor: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isGrayscaleEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isGuidedAccessEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isDarkerSystemColorsEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isInvertColorsEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isMonoAudioEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isOnOffSwitchLabelsEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isReduceMotionEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isReduceTransparencyEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isShakeToUndoEnabled: Bool { true } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isSpeakScreenEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
    @MainActor public static var isSpeakSelectionEnabled: Bool { false } // docs/spec/UIKit/ObjectAccessibility.md, U11
}
