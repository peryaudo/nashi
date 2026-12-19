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
func probe_UIKit_DrawRect_hierarchy_order_render(_ r: Recorder) {
    let v = drawingView()
    let a = drawingView(CGRect(x: 0, y: 0, width: 30, height: 30))
    let b = drawingView(CGRect(x: 30, y: 0, width: 30, height: 30))
    let child = drawingView(CGRect(x: 0, y: 0, width: 20, height: 20))
    v.addSubview(a)
    v.addSubview(b)
    a.addSubview(child)
    var order: [Int] = []
    for (index, view) in [v, a, b, child].enumerated() {
        view.paint = { _, _ in order.append(index) }
        view.setNeedsDisplay()
    }
    let c = CGContext(data: nil, width: 80, height: 80, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    v.layer.render(in: c)
    r.record("order", order)
}
