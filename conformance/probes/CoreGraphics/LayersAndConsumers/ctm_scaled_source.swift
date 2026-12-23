// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Makes a layer of a context UIKit made, fills a rectangle with a fractional side in it, draws it,
// and samples the context's pixels on both sides of that side.
@MainActor
private func observeLayer(_ r: Recorder, _ name: String, _ source: CGContext, _ scale: Int) {
    let layer = CGLayer(source, size: CGSize(width: 10, height: 8), auxiliaryInfo: nil)!
    let inner = layer.context!
    let t = inner.ctm
    r.record(name + "Size", layer.size)
    r.record(name + "CTM", [t.a, t.b, t.c, t.d, t.tx, t.ty])
    r.record(name + "Clip", inner.boundingBoxOfClipPath, as: .geometry)
    r.record(name + "Dimensions", [inner.width, inner.height])
    inner.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    inner.fill(CGRect(x: 0, y: 0, width: 4.5, height: 4))
    source.draw(layer, at: CGPoint(x: 2, y: 2))
    guard let image = source.makeImage() else {
        r.record(name + "Image", false)
        return
    }
    let c = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let edge = 13 * scale / 2
    let points = [3, 9].flatMap { y in [edge - 2, edge - 1, edge, edge + 1].map { ($0, y * scale) } }
    r.record(name + "Pixels", points.map { x, row -> [Double] in
        guard x < c.width, row < c.height else { return [] }
        return (0..<4).map { Double(bytes[row * c.bytesPerRow + x * 4 + $0]) / 255 }
    }, as: .sample)
    withExtendedLifetime(c) {}
}

@MainActor
private final class LayerDrawingView: UIView {
    var observe: ((CGContext) -> Void)?

    override func draw(_ rect: CGRect) {
        if let c = UIGraphicsGetCurrentContext() {
            observe?(c)
        }
    }
}

@MainActor
func probe_CoreGraphics_LayersAndConsumers_ctm_scaled_source(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func matrix(_ c: CGContext) -> [CGFloat] {
        let t = c.ctm
        return [t.a, t.b, t.c, t.d, t.tx, t.ty]
    }
    let scales: [(String, CGFloat, CGFloat)] = [("identity", 1, 1), ("double", 2, 2), ("uneven", 3, 1.5)]
    for (name, x, y) in scales {
        let c = bitmap(64, 64)
        c.scaleBy(x: x, y: y)
        let layer = CGLayer(c, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
        r.record(name + "CTM", matrix(layer.context!))
        r.record(name + "Pixels", [layer.context!.width, layer.context!.height])
        withExtendedLifetime(c) {}
    }
    let size = CGSize(width: 16, height: 16)
    for scale in [1, 2] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = CGFloat(scale)
        format.opaque = false
        format.preferredRange = .standard
        _ = UIGraphicsImageRenderer(size: size, format: format).image { context in
            observeLayer(r, "renderer\(scale)", context.cgContext, scale)
        }
        UIGraphicsBeginImageContextWithOptions(size, false, CGFloat(scale))
        if let current = UIGraphicsGetCurrentContext() {
            observeLayer(r, "imageContext\(scale)", current, scale)
        }
        UIGraphicsEndImageContext()
        let view = LayerDrawingView(frame: CGRect(origin: .zero, size: size))
        view.isOpaque = false
        view.backgroundColor = nil
        view.contentScaleFactor = CGFloat(scale)
        view.observe = { observeLayer(r, "view\(scale)", $0, scale) }
        view.layer.setNeedsDisplay()
        view.layer.displayIfNeeded()
    }
}
