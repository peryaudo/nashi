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

// The alpha of every pixel of one row and of one column of the context's bitmap, both through the
// pixel three points from the top left.
private func strip(_ r: Recorder, _ name: String, _ source: CGContext, _ scale: Int) {
    guard let image = source.makeImage() else {
        r.record(name + "Image", false)
        return
    }
    let c = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    func alpha(_ x: Int, _ y: Int) -> Double {
        Double(bytes[y * c.bytesPerRow + x * 4 + 3]) / 255
    }
    let through = 3 * scale
    guard through < c.width, through < c.height else { return }
    r.record(name + "Row", (0..<c.width).map { alpha($0, through) }, as: .sample)
    r.record(name + "Column", (0..<c.height).map { alpha(through, $0) }, as: .sample)
    withExtendedLifetime(c) {}
}

// A square with a fractional side, through a layer of the view's context, filled into that context
// itself, and through the same layer into a bitmap context of the same scale and orientation.
@MainActor
private func observeEdges(_ r: Recorder, _ current: CGContext, _ scale: Int) {
    let whole = CGRect(x: 0, y: 0, width: 16, height: 16)
    let sides: [(String, CGFloat)] = [("Quarter", 4.25), ("Half", 4.5), ("ThreeQuarters", 4.75)]
    for (label, side) in sides {
        let name = "view\(scale)\(label)"
        let layer = CGLayer(current, size: CGSize(width: 10, height: 8), auxiliaryInfo: nil)!
        layer.context!.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        layer.context!.fill(CGRect(x: 0, y: 0, width: side, height: side))

        current.clear(whole)
        current.draw(layer, at: CGPoint(x: 2, y: 2))
        strip(r, name + "Layer", current, scale)

        current.clear(whole)
        current.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        current.fill(CGRect(x: 2, y: 2, width: side, height: side))
        strip(r, name + "Direct", current, scale)

        let other = CGContext(data: nil, width: 16 * scale, height: 16 * scale, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        other.translateBy(x: 0, y: CGFloat(16 * scale))
        other.scaleBy(x: CGFloat(scale), y: CGFloat(-scale))
        other.draw(layer, at: CGPoint(x: 2, y: 2))
        strip(r, name + "Bitmap", other, scale)
        withExtendedLifetime(other) {}
    }
}

// Shapes other than a straight edge of an opaque fill, each drawn through a layer of the view's context
// into a bitmap context, and filled or stroked into a bitmap context directly, at the same place.
private func observeShapes(_ r: Recorder, _ current: CGContext) {
    func flippedBitmap() -> CGContext {
        let c = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.translateBy(x: 0, y: 16)
        c.scaleBy(x: 1, y: -1)
        return c
    }
    // The alpha of the 8 by 8 pixels from (2, 2), row by row.
    func block(_ c: CGContext) -> [Double] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return (2..<10).flatMap { y in (2..<10).map { x in Double(bytes[y * c.bytesPerRow + x * 4 + 3]) / 255 } }
    }
    let shapes: [(String, (CGContext) -> Void)] = [
        ("corner", { $0.fill(CGRect(x: 0, y: 0, width: 4.5, height: 4.5)) }),
        ("ellipse", { $0.fillEllipse(in: CGRect(x: 0, y: 0, width: 7, height: 7)) }),
        ("stroke", { c in
            c.setLineWidth(1)
            c.move(to: CGPoint(x: 0, y: 3))
            c.addLine(to: CGPoint(x: 7, y: 3))
            c.strokePath()
        }),
        ("translucent", { c in
            c.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.5)
            c.fill(CGRect(x: 0, y: 0, width: 4.5, height: 4.5))
        }),
    ]
    for (name, draw) in shapes {
        let layer = CGLayer(current, size: CGSize(width: 10, height: 8), auxiliaryInfo: nil)!
        let inner = layer.context!
        inner.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        inner.setStrokeColor(red: 1, green: 0, blue: 0, alpha: 1)
        draw(inner)
        let drawn = flippedBitmap()
        drawn.draw(layer, at: CGPoint(x: 2, y: 2))
        if name == "ellipse" {
            // The values are the curve rasterizer's, so only the equality is recorded here. The direct
            // fill is made the way the layer's is, in an unflipped bitmap that is then drawn.
            let like = CGContext(data: nil, width: 10, height: 8, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            like.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
            draw(like)
            let placed = flippedBitmap()
            placed.draw(like.makeImage()!, in: CGRect(x: 2, y: 2, width: 10, height: 8))
            r.record(name + "LayerMatchesDirect", block(drawn) == block(placed))
            withExtendedLifetime((drawn, like, placed)) {}
            continue
        }
        r.record(name + "Layer", block(drawn), as: .sample)
        let direct = flippedBitmap()
        direct.translateBy(x: 2, y: 2)
        direct.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        direct.setStrokeColor(red: 1, green: 0, blue: 0, alpha: 1)
        draw(direct)
        r.record(name + "Direct", block(direct), as: .sample)
        withExtendedLifetime((drawn, direct)) {}
    }
}

// Fills of rectangles other than one upright one: through a layer of the view's context, and into a
// bitmap context of the same scale directly. And the two transforms the layer's context reports.
private func observeFills(_ r: Recorder, _ current: CGContext, _ scale: Int) {
    func flippedBitmap() -> CGContext {
        let c = CGContext(data: nil, width: 16 * scale, height: 16 * scale, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.translateBy(x: 0, y: CGFloat(16 * scale))
        c.scaleBy(x: CGFloat(scale), y: CGFloat(-scale))
        return c
    }
    // The alpha of the pixels of the 8 by 8 points from (2, 2), row by row.
    func block(_ c: CGContext) -> [Double] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        let range = (2 * scale)..<(10 * scale)
        return range.flatMap { y in range.map { x in Double(bytes[y * c.bytesPerRow + x * 4 + 3]) / 255 } }
    }
    let fills: [(String, (CGContext) -> Void)] = [
        // Two apart, and two that meet in the middle of a pixel.
        ("apart", { $0.fill([CGRect(x: 0, y: 0, width: 2.25, height: 4.5), CGRect(x: 4, y: 0, width: 2.5, height: 4.5)]) }),
        ("meeting", { $0.fill([CGRect(x: 0, y: 0, width: 2.25, height: 4.5), CGRect(x: 2.25, y: 0, width: 2.25, height: 4.5)]) }),
        ("rotated", { c in
            c.translateBy(x: 3, y: 0)
            c.rotate(by: 0.5)
            c.fill(CGRect(x: 0, y: 0, width: 5, height: 4))
        }),
        ("quarterTurn", { c in
            c.translateBy(x: 6, y: 0)
            c.rotate(by: .pi / 2)
            c.fill(CGRect(x: 0, y: 0, width: 4.5, height: 4.5))
        }),
        ("sheared", { c in
            c.concatenate(CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0))
            c.fill(CGRect(x: 0, y: 0, width: 4.5, height: 4.5))
        }),
        ("path", { c in
            c.addRect(CGRect(x: 0, y: 0, width: 4.5, height: 4.5))
            c.fillPath()
        }),
    ]
    for (label, fill) in fills {
        let name = "view\(scale)" + label
        let layer = CGLayer(current, size: CGSize(width: 10, height: 8), auxiliaryInfo: nil)!
        let inner = layer.context!
        inner.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        inner.saveGState()
        fill(inner)
        inner.restoreGState()
        let drawn = flippedBitmap()
        drawn.draw(layer, at: CGPoint(x: 2, y: 2))
        r.record(name + "Layer", block(drawn), as: .sample)
        let direct = flippedBitmap()
        direct.translateBy(x: 2, y: 2)
        direct.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        fill(direct)
        r.record(name + "Direct", block(direct), as: .sample)
        withExtendedLifetime((drawn, direct)) {}
    }
    let inner = CGLayer(current, size: CGSize(width: 10, height: 8), auxiliaryInfo: nil)!.context!
    func record(_ name: String) {
        let t = inner.userSpaceToDeviceSpaceTransform
        let m = inner.ctm
        r.record("view\(scale)" + name + "Device", [t.a, t.b, t.c, t.d, t.tx, t.ty])
        r.record("view\(scale)" + name + "User", [m.a, m.b, m.c, m.d, m.tx, m.ty])
    }
    record("Fresh")
    inner.translateBy(x: 3, y: 1)
    inner.scaleBy(x: 2, y: 0.5)
    record("Moved")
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
func probe_CoreGraphics_LayersAndConsumers_ctm_rotated_translated_source(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func matrix(_ c: CGContext) -> [CGFloat] {
        let t = c.ctm
        return [t.a, t.b, t.c, t.d, t.tx, t.ty]
    }
    let moved = bitmap(64, 64)
    moved.translateBy(x: 5, y: 9)
    let turned = bitmap(64, 64)
    turned.rotate(by: .pi / 2)
    let flipped = bitmap(64, 64)
    flipped.translateBy(x: 0, y: 64)
    flipped.scaleBy(x: 1, y: -1)
    for (name, c) in [("moved", moved), ("turned", turned), ("flipped", flipped)] {
        let layer = CGLayer(c, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
        r.record(name + "CTM", matrix(layer.context!))
        r.record(name + "Pixels", [layer.context!.width, layer.context!.height])
    }
    for scale in [1, 2, 3] {
        let view = LayerDrawingView(frame: CGRect(x: 0, y: 0, width: 16, height: 16))
        view.isOpaque = false
        view.backgroundColor = nil
        view.contentScaleFactor = CGFloat(scale)
        view.observe = {
            observeLayer(r, "view\(scale)", $0, scale)
            observeEdges(r, $0, scale)
            if scale == 1 {
                observeShapes(r, $0)
            }
            if scale < 3 {
                observeFills(r, $0, scale)
            }
        }
        view.layer.setNeedsDisplay()
        view.layer.displayIfNeeded()
    }
}
