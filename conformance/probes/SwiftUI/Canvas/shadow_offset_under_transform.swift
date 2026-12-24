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

@MainActor
func probe_SwiftUI_Canvas_shadow_offset_under_transform(_ r: Recorder) {
    canvas(r, width: 100, height: 100, points: [(50, 20), (60, 20), (20, 50), (20, 60), (50, 50), (70, 50)]) { context, _ in
        var scaled = context
        scaled.scaleBy(x: 2, y: 2)
        scaled.addFilter(.shadow(color: paint(0, 0, 1), radius: 0, x: 20, y: 0, options: .shadowOnly))
        scaled.fill(box(5, 5, 10, 10), with: ink(1, 0, 0))
        var turned = context
        turned.translateBy(x: 20, y: 70)
        turned.rotate(by: .degrees(90))
        turned.addFilter(.shadow(color: paint(0, 0.6, 0), radius: 0, x: -20, y: 0, options: .shadowOnly))
        turned.fill(box(-10, -10, 20, 20), with: ink(1, 0, 0))
    }
    let profile: [(Int, Int)] = [(10, 40), (14, 40), (18, 40), (22, 40), (26, 40), (40, 10), (40, 14), (40, 18), (40, 22), (40, 26)]
    canvas(r, points: profile, label: "blurScaled") { context, _ in
        context.scaleBy(x: 2, y: 2)
        context.addFilter(.blur(radius: 3))
        context.fill(box(10, 10, 20, 20), with: ink(1, 0, 0))
    }
    let uneven: [(Int, Int)] = [(18, 50), (24, 50), (28, 50), (32, 50), (36, 50), (48, 18), (48, 24), (48, 28), (48, 32), (48, 36)]
    canvas(r, points: uneven, label: "blurUneven") { context, _ in
        context.scaleBy(x: 3, y: 1)
        context.addFilter(.blur(radius: 4))
        context.fill(box(10, 30, 12, 40), with: ink(1, 0, 0))
    }
    canvas(r, points: profile, label: "shadowRadiusScaled") { context, _ in
        context.scaleBy(x: 2, y: 2)
        context.addFilter(.shadow(color: paint(0, 0, 1), radius: 6, options: .shadowOnly))
        context.fill(box(10, 10, 20, 20), with: ink(1, 0, 0))
    }
    canvas(r, points: uneven, label: "shadowRadiusUneven") { context, _ in
        context.scaleBy(x: 3, y: 1)
        context.addFilter(.shadow(color: paint(0, 0, 1), radius: 8, options: .shadowOnly))
        context.fill(box(10, 30, 12, 40), with: ink(1, 0, 0))
    }
    let moved: [(Int, Int)] = [(15, 20), (25, 20), (35, 20), (45, 20), (55, 20), (65, 20), (20, 35), (20, 55), (60, 60)]
    canvas(r, points: moved, label: "scaledAfterFilter") { context, _ in
        context.addFilter(.shadow(color: paint(0, 0, 1), radius: 0, x: 20, y: 0, options: .shadowOnly))
        context.scaleBy(x: 2, y: 2)
        context.fill(box(5, 5, 10, 10), with: ink(1, 0, 0))
    }
    canvas(r, points: moved, label: "resetAfterFilter") { context, _ in
        context.scaleBy(x: 2, y: 2)
        context.addFilter(.shadow(color: paint(0, 0, 1), radius: 0, x: 20, y: 0, options: .shadowOnly))
        context.transform = .identity
        context.fill(box(10, 10, 20, 20), with: ink(1, 0, 0))
    }
    canvas(r, points: moved, label: "turnedAfterFilter") { context, _ in
        context.addFilter(.shadow(color: paint(0, 0, 1), radius: 0, x: 30, y: 0, options: .shadowOnly))
        context.translateBy(x: 30, y: 10)
        context.rotate(by: .degrees(90))
        context.fill(box(0, 0, 20, 20), with: ink(1, 0, 0))
    }
    canvas(r, points: profile, label: "blurScaledAfterFilter") { context, _ in
        context.addFilter(.blur(radius: 4))
        context.scaleBy(x: 2, y: 2)
        context.fill(box(10, 10, 20, 20), with: ink(1, 0, 0))
    }
    canvas(r, points: profile, label: "blurResetAfterFilter") { context, _ in
        context.scaleBy(x: 2, y: 2)
        context.addFilter(.blur(radius: 4))
        context.transform = .identity
        context.fill(box(20, 20, 40, 40), with: ink(1, 0, 0))
    }
}
