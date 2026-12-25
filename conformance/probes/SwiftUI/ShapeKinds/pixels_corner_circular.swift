// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Case {
    let name: String
    let width: CGFloat
    let height: CGFloat
    let view: AnyView
}

private func item<V: View>(_ name: String, _ width: CGFloat, _ height: CGFloat, _ view: V) -> Case {
    Case(name: name, width: width, height: height, view: AnyView(view.frame(width: width, height: height)))
}

// The frame's origin in its window, which holds a centered stroke of width ten.
private let inset: CGFloat = 10

// The distances in points of the pixel rows from the top edge of a frame, and of the pixel
// columns from its leading edge. Those at half the shorter side or beyond it are left out, and
// one row and one column through the middle of the frame follow them.
private let distances: [CGFloat] = [0, 2, 6, 12, 22, 36, 56, 80]

private let notFound = -999

// Draws each shape alone, in black on white at a whole point, in a window of 200 points that
// holds the top leading quarter and the middle of the sides of each of them; the rest of a
// large shape lies outside the window. Pixel rows are read from the leading edge and pixel columns from the top edge of the
// frame at the screen's scale. A start is the index from the frame's edge of the first pixel
// that is not white (a gray below 251); the pixels are the gray and alpha of that one and the
// next four. With `bothEdges` an end is the index of the first white pixel after the start,
// with the four pixels before it and itself.
@MainActor
private func record(_ r: Recorder, _ cases: [Case], bothEdges: Bool = false) {
    let host = UIHostingController(rootView: AnyView(Color.white))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    host.view.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 1)
    let scale = window.screen.scale
    r.record("scale", Double(scale))
    for shape in cases {
        host.rootView = AnyView(Color.white
            .overlay(alignment: .topLeading) {
                shape.view.padding(.leading, inset).padding(.top, inset)
            }
            .ignoresSafeArea()
            .environment(\.locale, Locale(identifier: "en_US")))
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.01)
        window.layoutIfNeeded()
        read(r, host.view, scale: scale, shape: shape, bothEdges: bothEdges)
    }
}

@MainActor
private func read(_ r: Recorder, _ view: UIView, scale: CGFloat, shape: Case, bothEdges: Bool) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width * scale)
    let height = Int(size.height * scale)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record("unavailable_" + shape.name, true)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let stride = context.bytesPerRow

    func pixel(_ x: Int, _ y: Int) -> [Double] {
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * stride + x * 4
        return [Double(bytes[offset]) / 255, Double(bytes[offset + 3]) / 255]
    }
    func white(_ x: Int, _ y: Int) -> Bool {
        guard x >= 0, x < width, y >= 0, y < height else { return true }
        return bytes[y * stride + x * 4] >= 251
    }

    let left = Int(inset * scale)
    let top = Int(inset * scale)
    do {
        let kept = distances.filter { $0 < min(shape.width, shape.height) / 2 }
        for alongRow in [true, false] {
            // How far along the line the middle of the frame lies, and where the lines are.
            let half = Int((alongRow ? shape.width : shape.height) * scale / 2)
            let middle = Int((alongRow ? shape.height : shape.width) * scale / 2)
            let lines = kept.map { Int($0 * scale) } + [middle]
            var starts: [Int] = []
            var ends: [Int] = []
            var first: [[[Double]]] = []
            var last: [[[Double]]] = []
            for line in lines {
                func position(_ k: Int) -> (Int, Int) {
                    alongRow ? (left + k, top + line) : (left + line, top + k)
                }
                func isWhite(_ k: Int) -> Bool {
                    let at = position(k)
                    return white(at.0, at.1)
                }
                func color(_ k: Int) -> [Double] {
                    let at = position(k)
                    return pixel(at.0, at.1)
                }
                // Six points before the edge hold a centered stroke of width ten.
                let start = (-Int(6 * scale)..<half).first { !isWhite($0) }
                starts.append(start ?? notFound)
                first.append(start.map { from in (from..<from + 5).map(color) } ?? [])
                if bothEdges {
                    let end = start.flatMap { from in (from..<half).first { isWhite($0) } }
                    ends.append(end ?? notFound)
                    last.append(end.map { to in (to - 4..<to + 1).map(color) } ?? [])
                }
            }
            let key = shape.name + (alongRow ? "_row" : "_column")
            r.record(key + "Starts", starts)
            r.record(key + "Pixels", first, as: .sample)
            if bothEdges {
                r.record(key + "Ends", ends)
                r.record(key + "EndPixels", last, as: .sample)
            }
        }
    }
    withExtendedLifetime(context) {}
}
private let multiples: [(String, CGFloat)] = [("060", 0.6), ("065", 0.65), ("070", 0.7), ("080", 0.8), ("090", 0.9), ("095", 0.95), ("100", 1), ("120", 1.2)]

@MainActor
func probe_SwiftUI_ShapeKinds_pixels_corner_circular(_ r: Recorder) {
    var square = multiples.map { label, multiple in
        item("square" + label, 330, 330, RoundedRectangle(cornerRadius: multiple * 165, style: .circular).fill(Color.black))
    }
    square.append(item("circle", 330, 330, Circle().fill(Color.black)))
    square.append(item("squareCapsuleContinuous", 330, 330, Capsule(style: .continuous).fill(Color.black)))
    square.append(item("squareCapsuleCircular", 330, 330, Capsule(style: .circular).fill(Color.black)))
    var wide = multiples.map { label, multiple in
        item("wide" + label, 330, 165, RoundedRectangle(cornerRadius: multiple * 82.5, style: .circular).fill(Color.black))
    }
    wide.append(item("wideCapsuleContinuous", 330, 165, Capsule(style: .continuous).fill(Color.black)))
    wide.append(item("wideCapsuleCircular", 330, 165, Capsule(style: .circular).fill(Color.black)))
    let tall = [
        item("tallCapsuleContinuous", 165, 330, Capsule(style: .continuous).fill(Color.black)),
        item("tallCapsuleCircular", 165, 330, Capsule(style: .circular).fill(Color.black))
    ]
    record(r, square + wide + tall)
}
