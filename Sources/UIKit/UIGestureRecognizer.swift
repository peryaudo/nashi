// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIGestureRecognizer)
open class UIGestureRecognizer: NSObject {
    private final class Target {
        weak var object: AnyObject?
        let action: Selector
        init(_ object: AnyObject, _ action: Selector) { self.object = object; self.action = action }
    }
    private var targets: [Target] = []
    internal weak var owner: UIView?
    internal var activeTouch: UITouch?
    private var pendingTouches: [UITouch] = []
    private var actionTouch: UITouch?
    private var reportedTouch: UITouch? { actionTouch ?? activeTouch ?? pendingTouches.first }
    private final class Requirement {
        weak var recognizer: UIGestureRecognizer?
        init(_ recognizer: UIGestureRecognizer) { self.recognizer = recognizer }
    }
    private var requirements: [Requirement] = []
    internal var requiredRecognizers: [UIGestureRecognizer] { requirements.compactMap(\.recognizer) }
    public init(target: Any?, action: Selector?) {
        super.init()
        if let target, let action { addTarget(target, action: action) }
    }
    public convenience init?(coder: NSCoder) { nashiUnimplemented("UIGestureRecognizer.init(coder:)") }
    public override convenience init() { self.init(target: nil, action: nil) }
    open weak var delegate: (any UIGestureRecognizerDelegate)?
    open func addTarget(_ target: Any, action: Selector) {
        let object = target as AnyObject
        guard !targets.contains(where: { $0.object === object && $0.action == action }) else { return }
        targets.append(Target(object, action))
    }
    open func removeTarget(_ target: Any?, action: Selector?) {
        targets.removeAll { pair in
            (target == nil || pair.object === target as AnyObject?) && (action == nil || pair.action == action)
        }
    }
    open func location(in view: UIView?) -> CGPoint { reportedTouch?.location(in: view) ?? .zero }
    open func location(ofTouch touchIndex: Int, in view: UIView?) -> CGPoint {
        precondition(touchIndex >= 0 && touchIndex < numberOfTouches)
        return location(in: view)
    }
    open var numberOfTouches: Int { reportedTouch == nil ? 0 : 1 }
    open var state: State = .possible
    open var view: UIView? { owner }
    open var isEnabled = true {
        didSet {
            if !isEnabled, activeTouch != nil {
                activeTouch = nil
                state = .cancelled
                RunLoop.main.perform { [weak self] in
                    MainActor.assumeIsolated {
                        if self?.state == .cancelled { self?.state = .possible }
                    }
                }
            }
        }
    }
    open var cancelsTouchesInView = true
    open var delaysTouchesBegan = false
    open var delaysTouchesEnded = true
    open var name: String?
    open func require(toFail otherGestureRecognizer: UIGestureRecognizer) {
        if !requiredRecognizers.contains(where: { $0 === otherGestureRecognizer }) {
            requirements.append(Requirement(otherGestureRecognizer))
        }
    }
    internal func recognize() {
        guard let touch = activeTouch else { return }
        activeTouch = nil
        pendingTouches.append(touch)
        state = .recognized
        RunLoop.main.perform { [self] in
            MainActor.assumeIsolated {
                let recognizedTouch = pendingTouches.removeFirst()
                let previousActionTouch = actionTouch
                actionTouch = recognizedTouch
                state = .recognized
                for pair in targets {
                    if let object = pair.object {
                        _ = UIApplication.shared.sendAction(pair.action, to: object, from: self, for: nil)
                    }
                }
                actionTouch = previousActionTouch
                state = pendingTouches.isEmpty && actionTouch == nil ? .possible : .recognized
            }
        }
    }

    @frozen public struct State: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let possible = Self(rawValue: 0)!
        public static let began = Self(rawValue: 1)!
        public static let changed = Self(rawValue: 2)!
        public static let ended = Self(rawValue: 3)!
        public static let cancelled = Self(rawValue: 4)!
        public static let failed = Self(rawValue: 5)!
        public static var recognized: Self { .ended }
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
