// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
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
private func withFace(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: "LiberationSans-Regular", withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/LiberationSans-Regular.ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let added = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer { if added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) } }
    guard UIFont(name: "LiberationSans", size: 20)?.fontName == "LiberationSans" else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    body()
}

private func face(_ size: Double) -> Font {
    .custom("LiberationSans", fixedSize: size)
}

@MainActor
func probe_SwiftUI_Canvas_text_measured_size(_ r: Recorder) {
    withFace(r) {
        let journal = Journal()
        let texts = [("short", "Hi"), ("words", "alpha beta gamma delta"), ("lines", "one\ntwo three")]
        let areas = [("wide", CGSize(width: 500, height: 500)), ("narrow", CGSize(width: 60, height: 500)),
                     ("unbounded", CGSize(width: CGFloat.infinity, height: .infinity)), ("low", CGSize(width: 60, height: 20))]
        canvas(r, journal: journal) { context, _ in
            for (name, string) in texts {
                let resolved = context.resolve(Text(verbatim: string).font(face(20)))
                for (area, size) in areas {
                    let measured = resolved.measure(in: size)
                    journal.values[name + area] = [Double(measured.width), Double(measured.height)]
                }
            }
        }
        for (name, string) in texts {
            show(r, Text(verbatim: string).font(face(20)).measured(name), label: name + "View")
        }
        do {
        let journal = Journal()
        canvas(r, label: "baselines", journal: journal) { context, _ in
            for (name, string, size) in [("single", "Ag", 20.0), ("large", "Ag", 47.0), ("triple", "a\nb\nc", 20.0)] {
                let resolved = context.resolve(Text(verbatim: string).font(face(size)))
                let area = CGSize(width: 300, height: 300)
                journal.values[name] = [Double(resolved.firstBaseline(in: area)), Double(resolved.lastBaseline(in: area))]
            }
        }
        }
    }
}
