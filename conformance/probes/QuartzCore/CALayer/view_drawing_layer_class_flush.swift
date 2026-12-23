// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
    func take() -> [String] {
        defer { entries = [] }
        return entries
    }
}

private final class DrawingLayer: CALayer {
    var log: Log?
    override func draw(in ctx: CGContext) {
        log?.entries.append("draw(in:)")
    }
}

@MainActor
private final class LayerBackedView: UIView {
    override class var layerClass: AnyClass { DrawingLayer.self }
}

@MainActor
func probe_QuartzCore_CALayer_view_drawing_layer_class_flush(_ r: Recorder) {
    let log = Log()
    let view = LayerBackedView(frame: CGRect(x: 10, y: 10, width: 20, height: 20))
    (view.layer as? DrawingLayer)?.log = log
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    r.record("shown", log.take())
    view.layer.setNeedsDisplay()
    r.record("marked", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
    r.record("needsDisplay", view.layer.needsDisplay())
    r.record("hasContents", view.layer.contents != nil)
}
