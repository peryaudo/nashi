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
func probe_UIKit_DrawRect_context_state_next_call(_ r: Recorder) {
    let v = drawingView()
    var paths: [Bool] = []
    v.paint = { view, c in
        paths.append(c.isPathEmpty)
        c.fill(view.bounds)
        if view.calls.count == 1 {
            c.setFillColor(UIColor.red.cgColor)
            c.translateBy(x: 9, y: 5)
            c.clip(to: CGRect(x: 0, y: 0, width: 20, height: 20))
            c.addRect(CGRect(x: 1, y: 1, width: 4, height: 4))
        }
    }
    v.layer.displayIfNeeded()
    v.setNeedsDisplay()
    v.layer.displayIfNeeded()
    r.record("paths", paths)
    r.record("calls", v.calls)
    r.record("contexts", v.contexts)
    r.samples("rgba", v, size: v.bounds.size, points: [CGPoint(x: 15, y: 10), CGPoint(x: 45, y: 25), CGPoint(x: 25, y: 18), CGPoint(x: 55, y: 35)])
    r.record("afterRender", v.calls)
}
