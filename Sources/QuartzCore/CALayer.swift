// SPDX-License-Identifier: Apache-2.0

// Structural snapshot declarations from docs/spec/QuartzCore/CALayer.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(CALayer)
open class CALayer: NSObject {
    public override init() { nashiUnimplemented("CALayer.init()") }

    open var position: CGPoint {
        get { nashiUnimplemented("CALayer.position") }
        set { nashiUnimplemented("CALayer.position") }
    }
    open var anchorPoint: CGPoint {
        get { nashiUnimplemented("CALayer.anchorPoint") }
        set { nashiUnimplemented("CALayer.anchorPoint") }
    }
    open var bounds: CGRect {
        get { nashiUnimplemented("CALayer.bounds") }
        set { nashiUnimplemented("CALayer.bounds") }
    }
    open var transform: CATransform3D {
        get { nashiUnimplemented("CALayer.transform") }
        set { nashiUnimplemented("CALayer.transform") }
    }
    open var cornerRadius: CGFloat {
        get { nashiUnimplemented("CALayer.cornerRadius") }
        set { nashiUnimplemented("CALayer.cornerRadius") }
    }
    open var masksToBounds: Bool {
        get { nashiUnimplemented("CALayer.masksToBounds") }
        set { nashiUnimplemented("CALayer.masksToBounds") }
    }
    open var opacity: Float {
        get { nashiUnimplemented("CALayer.opacity") }
        set { nashiUnimplemented("CALayer.opacity") }
    }

    open func render(in ctx: CGContext) {
        nashiUnimplemented("CALayer.render(in:)")
    }
}
