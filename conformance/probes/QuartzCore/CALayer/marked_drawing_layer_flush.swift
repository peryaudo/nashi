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
func probe_QuartzCore_CALayer_marked_drawing_layer_flush(_ r: Recorder) {
    let log = Log()
    let layer = DrawingLayer()
    layer.log = log
    layer.frame = CGRect(x: 10, y: 10, width: 20, height: 20)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.layer.addSublayer(layer)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    _ = log.take()
    layer.setNeedsDisplay()
    r.record("marked", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
    r.record("needsDisplay", layer.needsDisplay())
    r.record("hasContents", layer.contents != nil)
}
