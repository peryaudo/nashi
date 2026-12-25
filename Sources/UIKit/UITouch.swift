// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UITouch)
open class UITouch: NSObject {
    internal var position = CGPoint.zero
    /// Where the finger came down, and where it was before its last move, in the window.
    internal var start = CGPoint.zero
    private var previousPosition: CGPoint?
    internal func move(to point: CGPoint) {
        previousPosition = position
        position = point
    }
    internal var beganDelivered = false
    /// The scroll view that has taken the finger from the content, and the offset the finger asks of it.
    internal weak var scroller: UIScrollView?
    /// The scroll view told that this finger is on it: the one that took it, or else the nearest.
    internal weak var touchedScroller: UIScrollView?
    internal func liftFromScroller() {
        touchedScroller?.fingerChanged?(.lifted)
        touchedScroller = nil
    }
    internal var scrollOffset = CGPoint.zero
    internal var followed: CGPoint?
    /// The finger has come far enough for the scroll views to have been asked, which happens once.
    internal var askedToScroll = false
    internal weak var hitView: UIView?
    internal weak var hitWindow: UIWindow?
    internal var count = 0
    internal var time: TimeInterval = 0
    internal var currentPhase: Phase = .began
    internal var recognizers: [UIGestureRecognizer]?
    open func location(in view: UIView?) -> CGPoint {
        guard let view, let window else { return position }
        return view.convert(position, from: window)
    }
    open func previousLocation(in view: UIView?) -> CGPoint {
        let previous = previousPosition ?? position
        guard let view, let window else { return previous }
        return view.convert(previous, from: window)
    }
    open var view: UIView? { hitView }
    open var window: UIWindow? { hitWindow }
    open var tapCount: Int { count }
    open var timestamp: TimeInterval { time }
    open var type: TouchType { .direct }
    open var phase: Phase { currentPhase }
    open var gestureRecognizers: [UIGestureRecognizer]? { recognizers }

    @frozen public struct Phase: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let began = Self(rawValue: 0)!
        public static let moved = Self(rawValue: 1)!
        public static let stationary = Self(rawValue: 2)!
        public static let ended = Self(rawValue: 3)!
        public static let cancelled = Self(rawValue: 4)!
        public static let regionEntered = Self(rawValue: 5)!
        public static let regionMoved = Self(rawValue: 6)!
        public static let regionExited = Self(rawValue: 7)!
    }

    @frozen public struct TouchType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let direct = Self(rawValue: 0)!
        public static let indirect = Self(rawValue: 1)!
        public static let pencil = Self(rawValue: 2)!
        public static let indirectPointer = Self(rawValue: 3)!
        @available(*, deprecated, message: "Use pencil.")
        public static var stylus: Self { .pencil }
    }
}
