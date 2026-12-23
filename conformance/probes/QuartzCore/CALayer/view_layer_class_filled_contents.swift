// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class FillingLayer: CALayer {
    override func draw(in ctx: CGContext) {
        ctx.setFillColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1)
        ctx.fill(bounds)
    }
}

@MainActor
private final class FilledView: UIView {
    override class var layerClass: AnyClass { FillingLayer.self }
}

@MainActor
func probe_QuartzCore_CALayer_view_layer_class_filled_contents(_ r: Recorder) {
    let view = FilledView(frame: CGRect(x: 10, y: 10, width: 20, height: 20))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    view.layer.setNeedsDisplay()
    CATransaction.flush()
    r.record("needsDisplay", view.layer.needsDisplay())
    r.record("hasContents", view.layer.contents != nil)
}
