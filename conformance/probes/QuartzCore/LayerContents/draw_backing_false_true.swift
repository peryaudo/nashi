// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_draw_backing_false_true(_ r: Recorder) {
    class PartialDrawingLayer: CALayer {
        var calls = 0
        override func draw(in ctx: CGContext) {
            calls += 1
            ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
            ctx.fill(CGRect(x: 0, y: 0, width: 24, height: 48))
        }
    }
    let size = CGSize(width: 48, height: 48)
    let host = UIView(frame: CGRect(origin: .zero, size: size))
    let layer = PartialDrawingLayer()
    layer.frame = host.bounds
    layer.contentsScale = 1
    layer.isOpaque = false
    layer.display()
    host.layer.addSublayer(layer)
    r.record("nilBeforeRender", layer.contents == nil)
    r.record("callsBeforeRender", layer.calls)
    r.samples("rgba", host, size: size, points: [CGPoint(x: 12.5, y: 24.5), CGPoint(x: 36.5, y: 24.5)])
    r.record("callsAfterRender", layer.calls)
    r.record("nilAfterRender", layer.contents == nil)
}
