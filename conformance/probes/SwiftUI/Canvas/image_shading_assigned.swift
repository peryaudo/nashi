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

// Left half red, right half blue, top quarter green: orientation and stretching show.
@MainActor
private func picture(width: Double, height: Double, scale: CGFloat) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    format.opaque = false
    format.preferredRange = .standard
    return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
        UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: width / 2, height: height))
        UIColor(red: 0, green: 0, blue: 1, alpha: 1).setFill()
        context.fill(CGRect(x: width / 2, y: 0, width: width / 2, height: height))
        UIColor(red: 0, green: 1, blue: 0, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: width, height: height / 4))
    }
}

@MainActor
func probe_SwiftUI_Canvas_image_shading_assigned(_ r: Recorder) {
    let template = Image(uiImage: picture(width: 20, height: 20, scale: 1).withRenderingMode(.alwaysTemplate))
    let original = Image(uiImage: picture(width: 20, height: 20, scale: 1))
    let points: [(Int, Int)] = [(5, 15), (15, 15), (35, 15), (45, 15), (65, 15), (75, 15), (95, 15), (105, 15)]
    canvas(r, width: 120, height: 30, points: points) { context, _ in
        context.draw(template, in: CGRect(x: 0, y: 0, width: 20, height: 20))
        var colored = context.resolve(template)
        colored.shading = .color(paint(0, 0.6, 0.6))
        context.draw(colored, in: CGRect(x: 30, y: 0, width: 20, height: 20))
        var graded = context.resolve(template)
        graded.shading = .linearGradient(Gradient(colors: [paint(0, 0, 0), paint(1, 1, 1)]),
                                         startPoint: CGPoint(x: 60, y: 0), endPoint: CGPoint(x: 80, y: 0))
        context.draw(graded, in: CGRect(x: 60, y: 0, width: 20, height: 20))
        var tinted = context.resolve(original)
        tinted.shading = .color(paint(0, 0.6, 0.6))
        context.draw(tinted, in: CGRect(x: 90, y: 0, width: 20, height: 20))
    }
}
