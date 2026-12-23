// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// A layer of a context that UIKit or Core Animation made: what it reports, and the alpha of the
// source's pixel rows three points from either end after it is drawn.
private func observeSource(_ r: Recorder, _ name: String, _ source: CGContext, _ scale: CGFloat) {
    let s = source.ctm
    r.record(name + "SourceCTM", [s.a, s.b, s.c, s.d, s.tx, s.ty])
    guard let layer = CGLayer(source, size: CGSize(width: 10, height: 8), auxiliaryInfo: nil) else {
        r.record(name + "Nil", true)
        return
    }
    let inner = layer.context!
    let t = inner.ctm
    r.record(name + "Size", layer.size)
    let d = inner.userSpaceToDeviceSpaceTransform
    r.record(name + "DeviceTransform", [d.a, d.b, d.c, d.d, d.tx, d.ty])
    r.record(name + "CTM", [t.a, t.b, t.c, t.d, t.tx, t.ty])
    inner.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    inner.fill(CGRect(x: 0, y: 0, width: 4.5, height: 4.5))
    source.draw(layer, at: CGPoint(x: 2, y: 2))
    guard let image = source.makeImage() else {
        r.record(name + "Image", false)
        return
    }
    let c = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    r.record(name + "Pixels", [c.width, c.height])
    let through = Int(3 * scale)
    guard through < c.height else { return }
    for (end, y) in [("Top", through), ("Bottom", c.height - 1 - through)] {
        r.record(name + end + "Row", (0..<c.width).map { Double(bytes[y * c.bytesPerRow + $0 * 4 + 3]) / 255 }, as: .sample)
    }
    withExtendedLifetime(c) {}
}

private final class SourceLayer: CALayer {
    var observe: ((CGContext) -> Void)?

    override func draw(in ctx: CGContext) {
        observe?(ctx)
    }
}

@MainActor
private final class LayerBackedView: UIView {
    override class var layerClass: AnyClass { SourceLayer.self }
}

@MainActor
private final class FractionalScaleView: UIView {
    var observe: ((CGContext) -> Void)?

    override func draw(_ rect: CGRect) {
        if let c = UIGraphicsGetCurrentContext() {
            observe?(c)
        }
    }
}

@MainActor
func probe_CoreGraphics_LayersAndConsumers_size_source_ctm(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let scaled = bitmap(64, 64)
    scaled.scaleBy(x: 2, y: 2)
    let moved = bitmap(64, 64)
    moved.translateBy(x: 7, y: 11)
    let first = CGLayer(scaled, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
    let second = CGLayer(moved, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
    r.record("scaledSize", first.size)
    r.record("translatedSize", second.size)
    withExtendedLifetime((scaled, moved)) {}
    let frame = CGRect(x: 0, y: 0, width: 16, height: 16)
    for scale in [1, 2] {
        let layer = SourceLayer()
        layer.frame = frame
        layer.isOpaque = false
        layer.contentsScale = CGFloat(scale)
        layer.observe = { observeSource(r, "layer\(scale)", $0, CGFloat(scale)) }
        layer.setNeedsDisplay()
        layer.displayIfNeeded()

        let view = LayerBackedView(frame: frame)
        view.isOpaque = false
        view.contentScaleFactor = CGFloat(scale)
        (view.layer as! SourceLayer).observe = { observeSource(r, "viewLayer\(scale)", $0, CGFloat(scale)) }
        view.layer.setNeedsDisplay()
        view.layer.displayIfNeeded()
    }
    let view = FractionalScaleView(frame: frame)
    view.isOpaque = false
    view.backgroundColor = nil
    view.contentScaleFactor = 1.5
    r.record("fractionalScale", view.contentScaleFactor)
    view.observe = { observeSource(r, "fractionalView", $0, 1.5) }
    view.layer.setNeedsDisplay()
    view.layer.displayIfNeeded()
}
