// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var setShown: ((Bool) -> Void)?
}

private struct Presenter: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.setShown = { shown = $0 }
        return Color(UIColor(red: 0.2, green: 0.9, blue: 0.6, alpha: 1))
            .ignoresSafeArea()
            .sheet(isPresented: $shown) {
                Color(UIColor(red: 0.7, green: 0.1, blue: 0.3, alpha: 1))
                    .ignoresSafeArea()
            }
    }
}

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
private func present(_ r: Recorder, style: UIUserInterfaceStyle,
                     observe: (UIWindow, UIViewController, Journal, () -> Void) -> Void) {
    let journal = Journal()
    let host = UIHostingController(rootView: Presenter(journal: journal))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let settle = {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.15)
        window.layoutIfNeeded()
    }
    defer {
        journal.setShown?(false)
        settle()
        journal.setShown = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    observe(window, host, journal, settle)
}

@MainActor
private func recordSheet(_ r: Recorder, _ window: UIWindow, _ host: UIViewController) {
    let presented = host.presentedViewController
    r.record("presented", presented != nil)
    if let presented {
        let frame = presented.view.convert(presented.view.bounds, to: window)
        r.record("sheetFrame", [Double(frame.minX), Double(frame.minY),
                                Double(frame.width), Double(frame.height)], as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_Sheet_copper_harbor_evening(_ r: Recorder) {
    present(r, style: .dark) { window, host, journal, settle in
        journal.setShown?(true)
        settle()
        recordSheet(r, window, host)
        guard let drawing = Drawing(window) else {
            r.record("drawingAvailable", false)
            return
        }
        recordCorners(r, drawing, left: 0, top: 62, width: 402, height: 812)
        let points: [(Double, Double)] = [(5, 5), (77, 25), (250, 45), (397, 57), (60, 468), (330, 700)]
        r.record("pointRGBA", points.map { drawing.color($0.0, $0.1) }, as: .sample)
    }
}
