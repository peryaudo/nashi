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
func probe_UIKit_DrawRect_forest_spruce_river(_ r: Recorder) {
    let v = drawingView(CGRect(x: 0, y: 0, width: 66, height: 48))
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 80))
    parent.backgroundColor = UIColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1)
    v.frame.origin = CGPoint(x: 10, y: 10)
    parent.addSubview(v)
    v.clearsContextBeforeDrawing = false
    v.paint = { view, c in
        c.setFillColor(UIColor(red: 0.25, green: 0.4, blue: 0.85, alpha: 1).cgColor)
        c.fill(view.bounds)
    }
    v.layer.displayIfNeeded()
    r.record("first", v.calls)
    v.paint = { _, c in
        c.setFillColor(UIColor(red: 0.65, green: 0.3, blue: 0.12, alpha: 1).cgColor)
        c.fill(CGRect(x: 0, y: 0, width: 24, height: 24))
    }
    v.setNeedsDisplay()
    v.layer.displayIfNeeded()
    r.record("calls", v.calls)
    r.record("contexts", v.contexts)
    r.samples("rgba", parent, size: parent.bounds.size, points: [CGPoint(x: 20, y: 20), CGPoint(x: 40, y: 35), CGPoint(x: 65, y: 45), CGPoint(x: 85, y: 65)])
    r.record("afterRender", v.calls)
}
