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
func probe_UIKit_DrawRect_orchard_elm_north(_ r: Recorder) {
    let v = drawingView()
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 180, height: 180))
    parent.backgroundColor = UIColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1)
    v.frame.origin = CGPoint(x: 45, y: 45)
    parent.addSubview(v)
    v.contentMode = .center
    v.contentScaleFactor = 1
    v.clipsToBounds = false
    v.paint = { view, c in
        let o = view.bounds.origin
        let patches: [(CGRect, UIColor)] = [
            (CGRect(x: 0, y: 0, width: 23, height: 18), .red),
            (CGRect(x: 23, y: 0, width: 37, height: 18), .blue),
            (CGRect(x: 0, y: 18, width: 34, height: 22), .yellow),
            (CGRect(x: 34, y: 18, width: 26, height: 22), .purple)
        ]
        for (rect, color) in patches {
            c.setFillColor(color.cgColor)
            c.fill(rect.offsetBy(dx: o.x, dy: o.y))
        }
    }
    v.layer.displayIfNeeded()
    r.record("first", v.calls)
    v.frame = CGRect(x: 45, y: 45, width: 80, height: 60)
    v.layer.displayIfNeeded()
    r.record("calls", v.calls)
    r.record("contexts", v.contexts)
    r.samples("rgba", parent, size: parent.bounds.size, points: [CGPoint(x: 10, y: 10), CGPoint(x: 50, y: 50), CGPoint(x: 50, y: 59), CGPoint(x: 50, y: 68), CGPoint(x: 50, y: 79), CGPoint(x: 50, y: 90), CGPoint(x: 50, y: 100), CGPoint(x: 61, y: 50), CGPoint(x: 61, y: 59), CGPoint(x: 61, y: 68), CGPoint(x: 61, y: 79), CGPoint(x: 61, y: 90), CGPoint(x: 61, y: 100), CGPoint(x: 73, y: 50), CGPoint(x: 73, y: 59), CGPoint(x: 73, y: 68), CGPoint(x: 73, y: 79), CGPoint(x: 73, y: 90), CGPoint(x: 73, y: 100), CGPoint(x: 84, y: 50), CGPoint(x: 84, y: 59), CGPoint(x: 84, y: 68), CGPoint(x: 84, y: 79), CGPoint(x: 84, y: 90), CGPoint(x: 84, y: 100), CGPoint(x: 97, y: 50), CGPoint(x: 97, y: 59), CGPoint(x: 97, y: 68), CGPoint(x: 97, y: 79), CGPoint(x: 97, y: 90), CGPoint(x: 97, y: 100), CGPoint(x: 110, y: 50), CGPoint(x: 110, y: 59), CGPoint(x: 110, y: 68), CGPoint(x: 110, y: 79), CGPoint(x: 110, y: 90), CGPoint(x: 110, y: 100), CGPoint(x: 120, y: 50), CGPoint(x: 120, y: 59), CGPoint(x: 120, y: 68), CGPoint(x: 120, y: 79), CGPoint(x: 120, y: 90), CGPoint(x: 120, y: 100), CGPoint(x: 160, y: 160)])
    r.record("afterRender", v.calls)
}
