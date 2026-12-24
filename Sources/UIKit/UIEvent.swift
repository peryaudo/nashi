// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
internal import NashiRuntime

@MainActor
@objc(UIEvent)
open class UIEvent: NSObject {
    /// The touch being delivered, and the other fingers that are down with it.
    internal var touch: UITouch?
    internal var others: [UITouch] = []
    // The recognizers of a delayed delivery, which the touch itself no longer lists.
    internal var recognizers: [UIGestureRecognizer]?
    open var allTouches: Set<UITouch>? { touch.map { Set([$0] + others) } }
    open var timestamp: TimeInterval { touch?.timestamp ?? 0 }
    open var type: EventType { touch == nil ? EventType(rawValue: -1)! : .touches }
    open var subtype: EventSubtype { .none }
    open func touches(for view: UIView) -> Set<UITouch>? { allTouches?.filter { $0.view === view } }
    open func touches(for window: UIWindow) -> Set<UITouch>? { allTouches?.filter { $0.window === window } }
    open func touches(for gesture: UIGestureRecognizer) -> Set<UITouch>? {
        let found = allTouches?.filter { (recognizers ?? $0.gestureRecognizers)?.contains { $0 === gesture } == true }
        return found?.isEmpty == false ? found : nil
    }

    @frozen public struct EventType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let touches = Self(rawValue: 0)!
        public static let motion = Self(rawValue: 1)!
        public static let remoteControl = Self(rawValue: 2)!
        public static let presses = Self(rawValue: 3)!
        public static let scroll = Self(rawValue: 10)!
        public static let hover = Self(rawValue: 11)!
        public static let transform = Self(rawValue: 14)!
    }

    @frozen public struct EventSubtype: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let none = Self(rawValue: 0)!
        public static let motionShake = Self(rawValue: 1)!
        public static let remoteControlPlay = Self(rawValue: 100)!
        public static let remoteControlPause = Self(rawValue: 101)!
        public static let remoteControlStop = Self(rawValue: 102)!
        public static let remoteControlTogglePlayPause = Self(rawValue: 103)!
        public static let remoteControlNextTrack = Self(rawValue: 104)!
        public static let remoteControlPreviousTrack = Self(rawValue: 105)!
        public static let remoteControlBeginSeekingBackward = Self(rawValue: 106)!
        public static let remoteControlEndSeekingBackward = Self(rawValue: 107)!
        public static let remoteControlBeginSeekingForward = Self(rawValue: 108)!
        public static let remoteControlEndSeekingForward = Self(rawValue: 109)!
    }

    @frozen public struct ButtonMask: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static func button(_ buttonNumber: Int) -> UIEvent.ButtonMask {
            guard (0...62).contains(buttonNumber) else { return [] }
            return Self(rawValue: 1 << Swift.max(0, buttonNumber - 1))
        }
        public static var primary: Self { button(1) }
        public static var secondary: Self { button(2) }
    }
}
