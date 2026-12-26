// SPDX-License-Identifier: Apache-2.0

// The accessibility members of NSObject and the UIAccessibility namespace
// (docs/spec/UIKit/ObjectAccessibility.md).
import Foundation
import CoreGraphics
internal import NashiRuntime

extension NSObject {
    @objc @MainActor open var isAccessibilityElement: Bool {
        get { nashiUnimplemented("NSObject.isAccessibilityElement") }
        set { nashiUnimplemented("NSObject.isAccessibilityElement") }
    }
    @objc @MainActor open var accessibilityLabel: String? {
        get { nashiUnimplemented("NSObject.accessibilityLabel") }
        set { nashiUnimplemented("NSObject.accessibilityLabel") }
    }
    @objc @MainActor open var accessibilityValue: String? {
        get { nashiUnimplemented("NSObject.accessibilityValue") }
        set { nashiUnimplemented("NSObject.accessibilityValue") }
    }
    @objc @MainActor open var accessibilityHint: String? {
        get { nashiUnimplemented("NSObject.accessibilityHint") }
        set { nashiUnimplemented("NSObject.accessibilityHint") }
    }
    @objc @MainActor open var accessibilityTraits: UIAccessibilityTraits {
        get { nashiUnimplemented("NSObject.accessibilityTraits") }
        set { nashiUnimplemented("NSObject.accessibilityTraits") }
    }
    @objc @MainActor open var accessibilityFrame: CGRect {
        get { nashiUnimplemented("NSObject.accessibilityFrame") }
        set { nashiUnimplemented("NSObject.accessibilityFrame") }
    }
    @objc @MainActor open var accessibilityElements: [Any]? {
        get { nashiUnimplemented("NSObject.accessibilityElements") }
        set { nashiUnimplemented("NSObject.accessibilityElements") }
    }
    @objc @MainActor open func accessibilityActivate() -> Bool { nashiUnimplemented("NSObject.accessibilityActivate()") }
}

/// The `@objc` members of `NSObject` need a type that bridges.
extension UIAccessibilityTraits: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber
    public func _bridgeToObjectiveC() -> NSNumber { nashiUnimplemented("UIAccessibilityTraits._bridgeToObjectiveC()") }
    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) {
        nashiUnimplemented("UIAccessibilityTraits._forceBridgeFromObjectiveC(_:result:)")
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) -> Bool {
        nashiUnimplemented("UIAccessibilityTraits._conditionallyBridgeFromObjectiveC(_:result:)")
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Self {
        nashiUnimplemented("UIAccessibilityTraits._unconditionallyBridgeFromObjectiveC(_:)")
    }
}

public struct UIAccessibility: BitwiseCopyable {
    public struct Notification: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public init(rawValue: UInt32) { nashiUnimplemented("UIAccessibility.Notification.init(rawValue:)") }
        public var rawValue: UInt32 { nashiUnimplemented("UIAccessibility.Notification.rawValue") }
        public static var announcement: UIAccessibility.Notification { nashiUnimplemented("UIAccessibility.Notification.announcement") }
        public static var layoutChanged: UIAccessibility.Notification { nashiUnimplemented("UIAccessibility.Notification.layoutChanged") }
        public static var screenChanged: UIAccessibility.Notification { nashiUnimplemented("UIAccessibility.Notification.screenChanged") }
        public static var pageScrolled: UIAccessibility.Notification { nashiUnimplemented("UIAccessibility.Notification.pageScrolled") }
        public static var pauseAssistiveTechnology: UIAccessibility.Notification { nashiUnimplemented("UIAccessibility.Notification.pauseAssistiveTechnology") }
        public static var resumeAssistiveTechnology: UIAccessibility.Notification { nashiUnimplemented("UIAccessibility.Notification.resumeAssistiveTechnology") }
    }

    public struct HearingDeviceEar: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt) { nashiUnimplemented("UIAccessibility.HearingDeviceEar.init(rawValue:)") }
        public var rawValue: UInt { nashiUnimplemented("UIAccessibility.HearingDeviceEar.rawValue") }
        public static var left: UIAccessibility.HearingDeviceEar { nashiUnimplemented("UIAccessibility.HearingDeviceEar.left") }
        public static var right: UIAccessibility.HearingDeviceEar { nashiUnimplemented("UIAccessibility.HearingDeviceEar.right") }
        public static var both: UIAccessibility.HearingDeviceEar { nashiUnimplemented("UIAccessibility.HearingDeviceEar.both") }
    }

    @MainActor public static func post(notification: UIAccessibility.Notification, argument: Any?) {
        nashiUnimplemented("UIAccessibility.post(notification:argument:)")
    }

    @MainActor public static var hearingDevicePairedEar: UIAccessibility.HearingDeviceEar {
        nashiUnimplemented("UIAccessibility.hearingDevicePairedEar")
    }
    @available(iOS, introduced: 14.0, deprecated: 26.1)
    @MainActor public static var buttonShapesEnabled: Bool { nashiUnimplemented("UIAccessibility.buttonShapesEnabled") }
    @MainActor public static var isVoiceOverRunning: Bool { nashiUnimplemented("UIAccessibility.isVoiceOverRunning") }
    @MainActor public static var isSwitchControlRunning: Bool { nashiUnimplemented("UIAccessibility.isSwitchControlRunning") }
    @MainActor public static var isAssistiveTouchRunning: Bool { nashiUnimplemented("UIAccessibility.isAssistiveTouchRunning") }
    @MainActor public static var isVideoAutoplayEnabled: Bool { nashiUnimplemented("UIAccessibility.isVideoAutoplayEnabled") }
    @MainActor public static var isBoldTextEnabled: Bool { nashiUnimplemented("UIAccessibility.isBoldTextEnabled") }
    @MainActor public static var isClosedCaptioningEnabled: Bool { nashiUnimplemented("UIAccessibility.isClosedCaptioningEnabled") }
    @MainActor public static var prefersCrossFadeTransitions: Bool { nashiUnimplemented("UIAccessibility.prefersCrossFadeTransitions") }
    @MainActor public static var shouldDifferentiateWithoutColor: Bool { nashiUnimplemented("UIAccessibility.shouldDifferentiateWithoutColor") }
    @MainActor public static var isGrayscaleEnabled: Bool { nashiUnimplemented("UIAccessibility.isGrayscaleEnabled") }
    @MainActor public static var isGuidedAccessEnabled: Bool { nashiUnimplemented("UIAccessibility.isGuidedAccessEnabled") }
    @MainActor public static var isDarkerSystemColorsEnabled: Bool { nashiUnimplemented("UIAccessibility.isDarkerSystemColorsEnabled") }
    @MainActor public static var isInvertColorsEnabled: Bool { nashiUnimplemented("UIAccessibility.isInvertColorsEnabled") }
    @MainActor public static var isMonoAudioEnabled: Bool { nashiUnimplemented("UIAccessibility.isMonoAudioEnabled") }
    @MainActor public static var isOnOffSwitchLabelsEnabled: Bool { nashiUnimplemented("UIAccessibility.isOnOffSwitchLabelsEnabled") }
    @MainActor public static var isReduceMotionEnabled: Bool { nashiUnimplemented("UIAccessibility.isReduceMotionEnabled") }
    @MainActor public static var isReduceTransparencyEnabled: Bool { nashiUnimplemented("UIAccessibility.isReduceTransparencyEnabled") }
    @MainActor public static var isShakeToUndoEnabled: Bool { nashiUnimplemented("UIAccessibility.isShakeToUndoEnabled") }
    @MainActor public static var isSpeakScreenEnabled: Bool { nashiUnimplemented("UIAccessibility.isSpeakScreenEnabled") }
    @MainActor public static var isSpeakSelectionEnabled: Bool { nashiUnimplemented("UIAccessibility.isSpeakSelectionEnabled") }
}
