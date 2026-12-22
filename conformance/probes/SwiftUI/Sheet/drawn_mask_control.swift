// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

/// The window drawn at three pixels per point, as sRGB bytes.
private struct Drawing {
    static let scale = 3
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = CGFloat(Drawing.scale)
        format.opaque = false
        format.preferredRange = .standard
        let size = window.bounds.size
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width) * Drawing.scale
        let height = Int(size.height) * Drawing.scale
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        withExtendedLifetime(context) {}
    }

    func pixel(column: Int, row: Int) -> [Double] {
        guard column >= 0, column < width, row >= 0, row < height else { return [] }
        let offset = row * rowBytes + column * 4
        return (0..<4).map { (Double(bytes[offset + $0]) / 255 * 1_000_000).rounded() / 1_000_000 }
    }

    /// The pixel that holds the point.
    func color(_ x: Double, _ y: Double) -> [Double] {
        pixel(column: Int(x * Double(Drawing.scale)), row: Int(y * Double(Drawing.scale)))
    }
}

private func distance(_ a: [Double], _ b: [Double]) -> Double {
    zip(a, b).reduce(0) { $0 + abs($1.0 - $1.1) }
}

/// Walks pixel by pixel from a corner side and returns how far, in points, the first pixel lies
/// that is nearer to the fill than to what the corner pixel shows. 0 when the corner pixel itself
/// shows the fill, -1 when no pixel within the limit is nearer to the fill.
private func cut(_ drawing: Drawing, fill: [Double], outside: [Double], limit: Int,
                 at position: (Int) -> (Int, Int)) -> Double {
    if distance(outside, fill) < 0.05 { return 0 }
    for step in 0..<(limit * Drawing.scale) {
        let (column, row) = position(step)
        let color = drawing.pixel(column: column, row: row)
        if distance(color, fill) < distance(color, outside) {
            return (Double(step) / Double(Drawing.scale) * 1_000_000).rounded() / 1_000_000
        }
    }
    return -1
}

/// The four corners of a filled rectangle given in points: the cut along the inward diagonal, and
/// along the lines 1, 4, 8 and 16 points inside each of the two edges.
private func recordCorners(_ r: Recorder, _ drawing: Drawing, left: Int, top: Int, width: Int, height: Int) {
    let scale = Drawing.scale
    let fill = drawing.color(Double(left + width / 2), Double(top + height / 2))
    r.record("fillRGBA", fill, as: .sample)
    let corners: [(String, Int, Int, Int, Int)] = [
        ("topLeft", left * scale, top * scale, 1, 1),
        ("topRight", (left + width) * scale - 1, top * scale, -1, 1),
        ("bottomLeft", left * scale, (top + height) * scale - 1, 1, -1),
        ("bottomRight", (left + width) * scale - 1, (top + height) * scale - 1, -1, -1)
    ]
    for (name, column, row, dx, dy) in corners {
        let outside = drawing.pixel(column: column, row: row)
        r.record(name + "CornerRGBA", outside, as: .sample)
        r.record(name + "DiagonalCut", cut(drawing, fill: fill, outside: outside, limit: 60) {
            (column + dx * $0, row + dy * $0)
        }, as: .geometry)
        var horizontal: [Double] = []
        var vertical: [Double] = []
        for depth in [1, 4, 8, 16] {
            let inner = depth * scale
            horizontal.append(cut(drawing, fill: fill, outside: outside, limit: 130) {
                (column + dx * $0, row + dy * inner)
            })
            vertical.append(cut(drawing, fill: fill, outside: outside, limit: 130) {
                (column + dx * inner, row + dy * $0)
            })
        }
        r.record(name + "HorizontalEdgeCuts", horizontal, as: .geometry)
        r.record(name + "VerticalEdgeCuts", vertical, as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_Sheet_drawn_mask_control(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    let controller = UIViewController()
    controller.view.backgroundColor = UIColor(red: 1, green: 0.5, blue: 0, alpha: 1)
    let circular = UIView(frame: CGRect(x: 20, y: 80, width: 240, height: 300))
    let continuous = UIView(frame: CGRect(x: 20, y: 420, width: 240, height: 300))
    continuous.layer.cornerCurve = .continuous
    for view in [circular, continuous] {
        view.layer.cornerRadius = 38
        view.layer.masksToBounds = true
        let child = UIView(frame: view.bounds)
        child.backgroundColor = UIColor(red: 0, green: 0.25, blue: 0.75, alpha: 1)
        view.addSubview(child)
        controller.view.addSubview(view)
    }
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    window.windowScene = scene
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    guard let drawing = Drawing(window) else {
        r.record("drawingAvailable", false)
        return
    }
    recordCorners(r, drawing, left: 20, top: 80, width: 240, height: 300)
    let fill = drawing.color(140, 570)
    let outside = drawing.color(20, 420)
    r.record("continuousCornerRGBA", outside, as: .sample)
    r.record("continuousDiagonalCut", cut(drawing, fill: fill, outside: outside, limit: 60) {
        (20 * Drawing.scale + $0, 420 * Drawing.scale + $0)
    }, as: .geometry)
    r.record("continuousEdgeCuts", [1, 4, 8, 16].map { depth in
        cut(drawing, fill: fill, outside: outside, limit: 130) {
            (20 * Drawing.scale + $0, (420 + depth) * Drawing.scale)
        }
    }, as: .geometry)
}
