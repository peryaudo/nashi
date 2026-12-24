// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var values: [String: [Double]] = [:]
    var renders = 0
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

private func paint(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double = 1) -> Color {
    Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
}

private func ink(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double = 1) -> GraphicsContext.Shading {
    .color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
}

private func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> Path {
    Path(CGRect(x: x, y: y, width: width, height: height))
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private func matrix(_ t: CGAffineTransform) -> [Double] {
    [Double(t.a), Double(t.b), Double(t.c), Double(t.d), Double(t.tx), Double(t.ty)]
}

// Sample points are relative to the point (40, 160) of the window, where the content starts.
@MainActor
private func capture(_ r: Recorder, _ label: String, _ view: UIView, _ points: [(Int, Int)]) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let values = points.map { dx, dy -> [Double] in
        let x = 40 + dx
        let y = 160 + dy
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record(label + "Samples", values, as: .sample)
    withExtendedLifetime(context) {}
}

@MainActor
private final class Stage {
    let journal: Journal
    let host: UIHostingController<AnyView>
    let window: UIWindow

    init<V: View>(_ content: V, journal: Journal, style: UIUserInterfaceStyle = .light) {
        self.journal = journal
        let root = content
            .padding(.leading, 40).padding(.top, 160)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .ignoresSafeArea()
            .environment(\.locale, Locale(identifier: "en_US"))
            .onPreferenceChange(Frames.self) { journal.frames = $0 }
        host = UIHostingController(rootView: AnyView(root))
        window = UIWindow(frame: UIScreen.main.bounds)
        window.overrideUserInterfaceStyle = style
        window.rootViewController = host
        window.makeKeyAndVisible()
        settle()
    }

    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
    }

    func close() {
        window.isHidden = true
        window.rootViewController = nil
    }
}

@MainActor
private func report(_ r: Recorder, _ label: String, _ journal: Journal) {
    if !journal.frames.isEmpty { r.record(label + "Frames", journal.frames, as: .geometry) }
    for key in journal.values.keys.sorted() {
        r.record(label + "_" + key, journal.values[key] ?? [])
    }
}

@MainActor
private func show<V: View>(_ r: Recorder, _ content: V, journal: Journal = Journal(),
                           points: [(Int, Int)] = [], style: UIUserInterfaceStyle = .light,
                           label: String = "shown") {
    let stage = Stage(content, journal: journal, style: style)
    defer { stage.close() }
    report(r, label, journal)
    if !points.isEmpty { capture(r, label, stage.host.view, points) }
}

@MainActor
private func canvas(_ r: Recorder, width: Double = 100, height: Double = 100,
                    points: [(Int, Int)] = [], style: UIUserInterfaceStyle = .light,
                    label: String = "shown", journal: Journal = Journal(),
                    _ render: @escaping (inout GraphicsContext, CGSize) -> Void) {
    let view = Canvas { context, size in
        journal.values["rendererSize"] = [Double(size.width), Double(size.height)]
        render(&context, size)
    }
    .frame(width: width, height: height)
    .measured("canvas")
    show(r, view, journal: journal, points: points, style: style, label: label)
}

private func diamond(_ rect: CGRect) -> Path {
    var path = Path()
    path.move(to: CGPoint(x: rect.midX, y: rect.minY))
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
    path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
    path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
    path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
    return path
}

@MainActor
func probe_SwiftUI_Canvas_clip_bounding_rect(_ r: Recorder) {
    let journal = Journal()
    canvas(r, journal: journal) { context, _ in
        func rect(_ c: GraphicsContext) -> [Double] { numbers(c.clipBoundingRect) }
        journal.values["none"] = rect(context)
        var one = context
        one.clip(to: box(10, 20, 50, 40))
        journal.values["one"] = rect(one)
        var moved = one
        moved.translateBy(x: 5, y: 10)
        journal.values["translated"] = rect(moved)
        moved.scaleBy(x: 2, y: 4)
        journal.values["scaled"] = rect(moved)
        var two = one
        two.clip(to: box(30, 30, 60, 60))
        journal.values["overlap"] = rect(two)
        two.clip(to: box(0, 0, 5, 5))
        journal.values["disjoint"] = rect(two)
        var round = context
        round.clip(to: diamond(CGRect(x: 20, y: 20, width: 40, height: 40)))
        journal.values["diamond"] = rect(round)
        var outside = context
        outside.clip(to: box(10, 10, 20, 20), options: .inverse)
        journal.values["inverse"] = rect(outside)
    }
    let layers = Journal()
    canvas(r, label: "layer", journal: layers) { context, _ in
        func masked(_ base: GraphicsContext, _ options: GraphicsContext.ClipOptions, _ area: Path, _ alpha: Double) -> [Double] {
            var copy = base
            copy.clipToLayer(options: options) { mask in
                mask.fill(area, with: ink(0, 0, 0, alpha))
            }
            return numbers(copy.clipBoundingRect)
        }
        let area = box(10, 20, 30, 40)
        layers.values["plain"] = masked(context, [], area, 1)
        layers.values["inverse"] = masked(context, .inverse, area, 1)
        layers.values["faint"] = masked(context, [], area, 0.25)
        layers.values["empty"] = masked(context, [], Path(), 1)
        layers.values["emptyInverse"] = masked(context, .inverse, Path(), 1)
        var clipped = context
        clipped.clip(to: box(25, 5, 60, 30))
        layers.values["afterClip"] = masked(clipped, [], area, 1)
        layers.values["afterClipInverse"] = masked(clipped, .inverse, area, 1)
        var shifted = context
        shifted.translateBy(x: 15, y: 5)
        layers.values["translated"] = masked(shifted, [], area, 1)
        func stroked(_ path: Path, _ width: Double) -> [Double] {
            var copy = context
            copy.clipToLayer { mask in
                mask.stroke(path, with: ink(0, 0, 0), lineWidth: width)
            }
            return numbers(copy.clipBoundingRect)
        }
        let fraction = box(10.1, 20.45, 30.4, 40.2)
        layers.values["fraction"] = masked(context, [], fraction, 1)
        layers.values["fractionFaint"] = masked(context, [], fraction, 0.25)
        layers.values["fractionPath"] = {
            var copy = context
            copy.clip(to: fraction)
            return numbers(copy.clipBoundingRect)
        }()
        layers.values["diamondMask"] = masked(context, [], diamond(CGRect(x: 20.2, y: 10.6, width: 41.3, height: 33.7)), 1)
        var scaled = context
        scaled.scaleBy(x: 1.7, y: 2.3)
        layers.values["fractionScaled"] = masked(scaled, [], fraction, 1)
        var slant = Path()
        slant.move(to: CGPoint(x: 15.2, y: 25.6))
        slant.addLine(to: CGPoint(x: 55.7, y: 66.3))
        layers.values["strokedSlant"] = stroked(slant, 7)
        layers.values["strokedBox"] = stroked(fraction, 3.3)
    }
}
