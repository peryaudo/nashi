// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UITouch)
open class UITouch: NSObject {
    open func location(in view: UIView?) -> CGPoint { nashiUnimplemented("UITouch.location(in:)") }
    open func previousLocation(in view: UIView?) -> CGPoint { nashiUnimplemented("UITouch.previousLocation(in:)") }
    open var view: UIView? { nashiUnimplemented("UITouch.view") }
    open var window: UIWindow? { nashiUnimplemented("UITouch.window") }
    open var tapCount: Int { nashiUnimplemented("UITouch.tapCount") }
    open var timestamp: TimeInterval { nashiUnimplemented("UITouch.timestamp") }
    open var type: UITouch.TouchType { nashiUnimplemented("UITouch.type") }
    open var phase: UITouch.Phase { nashiUnimplemented("UITouch.phase") }
    open var gestureRecognizers: [UIGestureRecognizer]? { nashiUnimplemented("UITouch.gestureRecognizers") }

    public enum Phase: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case began
        case moved
        case stationary
        case ended
        case cancelled
        case regionEntered
        case regionMoved
        case regionExited
        public init?(rawValue: Int) { nashiUnimplemented("UITouch.Phase.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UITouch.Phase.rawValue") }
    }

    public enum TouchType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case direct
        case indirect
        case pencil
        case indirectPointer
        @available(*, deprecated, message: "Use pencil.")
        public static var stylus: UITouch.TouchType { nashiUnimplemented("UITouch.TouchType.stylus") }
        public init?(rawValue: Int) { nashiUnimplemented("UITouch.TouchType.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UITouch.TouchType.rawValue") }
    }
}
