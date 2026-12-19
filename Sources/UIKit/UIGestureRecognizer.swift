// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIGestureRecognizer)
open class UIGestureRecognizer: NSObject {
    public init(target: Any?, action: Selector?) { nashiUnimplemented("UIGestureRecognizer.init(target:action:)") }
    public convenience init?(coder: NSCoder) { nashiUnimplemented("UIGestureRecognizer.init(coder:)") }
    public override convenience init() { nashiUnimplemented("UIGestureRecognizer.init()") }
    open var delegate: (any UIGestureRecognizerDelegate)? {
        get { nashiUnimplemented("UIGestureRecognizer.delegate") }
        set { nashiUnimplemented("UIGestureRecognizer.delegate") }
    }
    open func addTarget(_ target: Any, action: Selector) { nashiUnimplemented("UIGestureRecognizer.addTarget(_:action:)") }
    open func removeTarget(_ target: Any?, action: Selector?) { nashiUnimplemented("UIGestureRecognizer.removeTarget(_:action:)") }
    open func location(in view: UIView?) -> CGPoint { nashiUnimplemented("UIGestureRecognizer.location(in:)") }
    open func location(ofTouch touchIndex: Int, in view: UIView?) -> CGPoint { nashiUnimplemented("UIGestureRecognizer.location(ofTouch:in:)") }
    open var numberOfTouches: Int { nashiUnimplemented("UIGestureRecognizer.numberOfTouches") }
    open var state: UIGestureRecognizer.State {
        get { nashiUnimplemented("UIGestureRecognizer.state") }
        set { nashiUnimplemented("UIGestureRecognizer.state") }
    }
    open var view: UIView? { nashiUnimplemented("UIGestureRecognizer.view") }
    open var isEnabled: Bool {
        get { nashiUnimplemented("UIGestureRecognizer.isEnabled") }
        set { nashiUnimplemented("UIGestureRecognizer.isEnabled") }
    }
    open var cancelsTouchesInView: Bool {
        get { nashiUnimplemented("UIGestureRecognizer.cancelsTouchesInView") }
        set { nashiUnimplemented("UIGestureRecognizer.cancelsTouchesInView") }
    }
    open var delaysTouchesBegan: Bool {
        get { nashiUnimplemented("UIGestureRecognizer.delaysTouchesBegan") }
        set { nashiUnimplemented("UIGestureRecognizer.delaysTouchesBegan") }
    }
    open var delaysTouchesEnded: Bool {
        get { nashiUnimplemented("UIGestureRecognizer.delaysTouchesEnded") }
        set { nashiUnimplemented("UIGestureRecognizer.delaysTouchesEnded") }
    }
    open var name: String? {
        get { nashiUnimplemented("UIGestureRecognizer.name") }
        set { nashiUnimplemented("UIGestureRecognizer.name") }
    }
    open func require(toFail otherGestureRecognizer: UIGestureRecognizer) { nashiUnimplemented("UIGestureRecognizer.require(toFail:)") }

    public enum State: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case possible
        case began
        case changed
        case ended
        case cancelled
        case failed
        public static var recognized: UIGestureRecognizer.State { nashiUnimplemented("UIGestureRecognizer.State.recognized") }
        public init?(rawValue: Int) { nashiUnimplemented("UIGestureRecognizer.State.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIGestureRecognizer.State.rawValue") }
    }
}

@MainActor
@objc(UIGestureRecognizerDelegate)
public protocol UIGestureRecognizerDelegate: NSObjectProtocol {
    @objc(gestureRecognizerShouldBegin:)
    optional func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool

    @objc(gestureRecognizer:shouldReceiveTouch:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool

    @objc(gestureRecognizer:shouldReceiveEvent:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive event: UIEvent) -> Bool

    @objc(gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool

    @objc(gestureRecognizer:shouldRequireFailureOfGestureRecognizer:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool

    @objc(gestureRecognizer:shouldBeRequiredToFailByGestureRecognizer:)
    optional func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool
}
