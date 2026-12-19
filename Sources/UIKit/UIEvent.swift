// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
internal import NashiRuntime

@MainActor
@objc(UIEvent)
open class UIEvent: NSObject {
    open var allTouches: Set<UITouch>? { nashiUnimplemented("UIEvent.allTouches") }
    open var timestamp: TimeInterval { nashiUnimplemented("UIEvent.timestamp") }
    open var type: UIEvent.EventType { nashiUnimplemented("UIEvent.type") }
    open var subtype: UIEvent.EventSubtype { nashiUnimplemented("UIEvent.subtype") }
    open func touches(for view: UIView) -> Set<UITouch>? { nashiUnimplemented("UIEvent.touches(for:)") }
    open func touches(for window: UIWindow) -> Set<UITouch>? { nashiUnimplemented("UIEvent.touches(for:)") }
    open func touches(for gesture: UIGestureRecognizer) -> Set<UITouch>? { nashiUnimplemented("UIEvent.touches(for:)") }

    public enum EventType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case touches
        case motion
        case remoteControl
        case presses
        case scroll
        case hover
        case transform
        public init?(rawValue: Int) { nashiUnimplemented("UIEvent.EventType.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIEvent.EventType.rawValue") }
    }

    public enum EventSubtype: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case none
        case motionShake
        case remoteControlPlay
        case remoteControlPause
        case remoteControlStop
        case remoteControlTogglePlayPause
        case remoteControlNextTrack
        case remoteControlPreviousTrack
        case remoteControlBeginSeekingBackward
        case remoteControlEndSeekingBackward
        case remoteControlBeginSeekingForward
        case remoteControlEndSeekingForward
        public init?(rawValue: Int) { nashiUnimplemented("UIEvent.EventSubtype.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIEvent.EventSubtype.rawValue") }
    }

    public struct ButtonMask: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: Int) { nashiUnimplemented("UIEvent.ButtonMask.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIEvent.ButtonMask.rawValue") }
        public static func button(_ buttonNumber: Int) -> UIEvent.ButtonMask { nashiUnimplemented("UIEvent.ButtonMask.button(_:)") }
        public static var primary: UIEvent.ButtonMask { nashiUnimplemented("UIEvent.ButtonMask.primary") }
        public static var secondary: UIEvent.ButtonMask { nashiUnimplemented("UIEvent.ButtonMask.secondary") }
    }
}
