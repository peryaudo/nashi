// SPDX-License-Identifier: Apache-2.0

// Structural snapshot declarations from docs/spec/UIKit/UIView.md.
import Foundation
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
    open var layer: CALayer { nashiUnimplemented("UIView.layer") }
}
