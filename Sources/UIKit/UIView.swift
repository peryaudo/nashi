// SPDX-License-Identifier: Apache-2.0

// Structural snapshot declarations from docs/spec/UIKit/UIView.md.
import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

@MainActor
@objc(UIResponder)
open class UIResponder: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UIResponder.init") }
}

@MainActor
@objc(UIView)
open class UIView: UIResponder {
    public init(frame: CGRect) { nashiUnimplemented("UIView.init(frame:)") }
    public convenience init() { nashiUnimplemented("UIView.init()") }

    open var subviews: [UIView] { nashiUnimplemented("UIView.subviews") }
    open var frame: CGRect {
        get { nashiUnimplemented("UIView.frame") }
        set { nashiUnimplemented("UIView.frame") }
    }
    open var bounds: CGRect {
        get { nashiUnimplemented("UIView.bounds") }
        set { nashiUnimplemented("UIView.bounds") }
    }
    open var center: CGPoint {
        get { nashiUnimplemented("UIView.center") }
        set { nashiUnimplemented("UIView.center") }
    }
    open var transform: CGAffineTransform {
        get { nashiUnimplemented("UIView.transform") }
        set { nashiUnimplemented("UIView.transform") }
    }
    open var clipsToBounds: Bool {
        get { nashiUnimplemented("UIView.clipsToBounds") }
        set { nashiUnimplemented("UIView.clipsToBounds") }
    }
    open var isHidden: Bool {
        get { nashiUnimplemented("UIView.isHidden") }
        set { nashiUnimplemented("UIView.isHidden") }
    }
    open var alpha: CGFloat {
        get { nashiUnimplemented("UIView.alpha") }
        set { nashiUnimplemented("UIView.alpha") }
    }
    open var backgroundColor: UIColor? {
        get { nashiUnimplemented("UIView.backgroundColor") }
        set { nashiUnimplemented("UIView.backgroundColor") }
    }
    open var tintColor: UIColor! {
        get { nashiUnimplemented("UIView.tintColor") }
        set { nashiUnimplemented("UIView.tintColor") }
    }
    open func tintColorDidChange() { nashiUnimplemented("UIView.tintColorDidChange()") }
    open var window: UIWindow? { nashiUnimplemented("UIView.window") }
    open func addSubview(_ view: UIView) { nashiUnimplemented("UIView.addSubview(_:)") }
    open func insertSubview(_ view: UIView, at index: Int) { nashiUnimplemented("UIView.insertSubview(_:at:)") }
    open func bringSubviewToFront(_ view: UIView) { nashiUnimplemented("UIView.bringSubviewToFront(_:)") }
    open func sendSubviewToBack(_ view: UIView) { nashiUnimplemented("UIView.sendSubviewToBack(_:)") }
    open func convert(_ rect: CGRect, to view: UIView?) -> CGRect { nashiUnimplemented("UIView.convert(_:to:)") }
    open func setNeedsLayout() { nashiUnimplemented("UIView.setNeedsLayout()") }
    open func layoutIfNeeded() { nashiUnimplemented("UIView.layoutIfNeeded()") }
    open var layer: CALayer { nashiUnimplemented("UIView.layer") }
}

@MainActor
@objc(UIWindow)
open class UIWindow: UIView {}
