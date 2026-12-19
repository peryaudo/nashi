// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class DrawingView: UIView {
    var calls: [[CGFloat]] = []
    var contexts: [[CGFloat]] = []
    var paint: ((DrawingView, CGContext) -> Void)?
    var invalidateOnce = false

    override func draw(_ rect: CGRect) {
        calls.append([rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
        guard let c = UIGraphicsGetCurrentContext() else { return }
        let t = c.ctm
        let clip = c.boundingBoxOfClipPath
        contexts.append([t.a, t.b, t.c, t.d, t.tx, t.ty,
                         clip.origin.x, clip.origin.y, clip.size.width, clip.size.height,
                         CGFloat(c.width), CGFloat(c.height), CGFloat(c.bitsPerPixel)])
        if invalidateOnce && calls.count == 1 { setNeedsDisplay() }
        if let paint {
            paint(self, c)
        } else {
            c.setFillColor(UIColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1).cgColor)
            c.fill(bounds)
        }
    }
}

@MainActor
private func drawingView(_ frame: CGRect = CGRect(x: 0, y: 0, width: 60, height: 40)) -> DrawingView {
    let v = DrawingView(frame: frame)
    v.contentMode = .scaleToFill
    v.isOpaque = false
    v.backgroundColor = nil
    v.contentScaleFactor = 1
    v.clearsContextBeforeDrawing = true
    return v
}

@MainActor
func probe_UIKit_DrawRect_entry_paint_state(_ r: Recorder) {
    let v = drawingView()
    var empty = false
    v.paint = { _, c in
        empty = c.isPathEmpty
        c.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        c.setLineWidth(10)
        c.stroke(CGRect(x: 30, y: 8, width: 20, height: 24))
        c.setFillColor(UIColor.orange.cgColor)
        c.fill(CGRect(x: 0, y: 20, width: 20, height: 20))
    }
    v.layer.displayIfNeeded()
    r.record("empty", empty)
    r.record("calls", v.calls)
    r.record("contexts", v.contexts)
    r.samples("rgba", v, size: v.bounds.size, points: [CGPoint(x: 10, y: 10), CGPoint(x: 30, y: 20), CGPoint(x: 10, y: 30)])
}
