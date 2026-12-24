// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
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
        ProbeRunLoop.run(for: 0.02)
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

@Observable
private final class Model {
    var width = 60.0
    var tint = 0.0
    var other = 0.0
    var dark = false
    var fontSize = 14.0
}

@MainActor
private final class Counts {
    var body = 0
    var renderer = 0
    var parent = 0
}

private struct Captured: View {
    let model: Model
    let counts: Counts
    var body: some View {
        counts.body += 1
        let width = model.width
        let tint = model.tint
        return Canvas { context, size in
            counts.renderer += 1
            context.fill(box(0, 0, 20, 20), with: ink(tint, 0, 0))
        }
        .frame(width: width, height: 40)
        .measured("canvas")
    }
}

private struct Inner: View {
    let model: Model
    let counts: Counts
    var body: some View {
        counts.body += 1
        return Canvas { context, size in
            counts.renderer += 1
            context.fill(box(0, 0, 20, 20), with: ink(model.tint, 0, 0))
        }
        .frame(width: 60, height: 40)
        .measured("canvas")
    }
}

@MainActor
private func phase(_ r: Recorder, _ label: String, _ stage: Stage, _ counts: Counts, points: [(Int, Int)] = [(10, 10)], _ change: () -> Void) {
    change()
    stage.settle()
    r.record(label + "Body", counts.body)
    r.record(label + "Renderer", counts.renderer)
    report(r, label, stage.journal)
    if !points.isEmpty { capture(r, label, stage.host.view, points) }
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
private final class Hooks {
    var change: (() -> Void)?
}

private struct Owned: View {
    let hooks: Hooks
    let counts: Counts
    @State private var tint = 0.0
    var body: some View {
        counts.body += 1
        return Canvas { context, size in
            counts.renderer += 1
            context.fill(box(0, 0, 20, 20), with: ink(tint, 0, 0))
        }
        .frame(width: 60, height: 40)
        .measured("canvas")
        .onAppear { hooks.change = { tint = 1 } }
    }
}

// Its stored values never change: only what it inherits from above does.
private struct Child: View {
    let journal: Journal
    let counts: Counts
    var body: some View {
        counts.body += 1
        return Canvas { context, size in
            counts.renderer += 1
            context.fill(box(0, 0, 20, 20), with: .foreground)
            context.fill(box(20, 0, 20, 20), with: .color(.primary))
            let measured = context.resolve(Text(verbatim: "Sample")).measure(in: CGSize(width: 500, height: 500))
            journal.values["measured"] = [Double(measured.width), Double(measured.height)]
        }
        .frame(width: 60, height: 40)
        .measured("canvas")
    }
}

private struct Parent: View {
    let model: Model
    let journal: Journal
    let counts: Counts
    var body: some View {
        counts.parent += 1
        let _ = model.other
        let color = model.tint == 0 ? paint(0, 0.6, 0.2) : paint(0.8, 0.1, 0.5)
        let scheme: ColorScheme = model.dark ? .dark : .light
        return Child(journal: journal, counts: counts)
            .foregroundStyle(color)
            .font(face(model.fontSize))
            .environment(\.colorScheme, scheme)
    }
}

// Several turns of the run loop with nothing changed.
@MainActor
private func wait() {
    ProbeRunLoop.turn(10)
    ProbeRunLoop.run(for: 0.03)
}

@MainActor
private func inner(_ r: Recorder, _ prefix: String, _ points: [(Int, Int)]) {
    let model = Model()
    let counts = Counts()
    let stage = Stage(Inner(model: model, counts: counts), journal: Journal())
    defer { stage.close() }
    phase(r, prefix + "first", stage, counts, points: points) {}
    phase(r, prefix + "idle", stage, counts, points: points) { wait() }
    phase(r, prefix + "tinted", stage, counts, points: points) { model.tint = 1 }
    phase(r, prefix + "tintedIdle", stage, counts, points: points) { wait() }
    phase(r, prefix + "unread", stage, counts, points: points) { model.other = 1 }
}

// `measured` takes what the canvas measures; the stage records only what its own journal holds.
@MainActor
private func environment(_ r: Recorder, _ prefix: String, _ points: [(Int, Int)], recordsSize: Bool) {
    let model = Model()
    let counts = Counts()
    let journal = Journal()
    let measured = recordsSize ? journal : Journal()
    let stage = Stage(Parent(model: model, journal: measured, counts: counts), journal: journal)
    defer { stage.close() }
    let changes: [(String, () -> Void)] = [
        ("environmentFirst", {}),
        ("environmentIdle", { wait() }),
        ("environmentUnread", { model.other = 1 }),
        ("environmentStyle", { model.tint = 1 }),
        ("environmentFont", { model.fontSize = 24 }),
        ("environmentScheme", { model.dark = true }),
    ]
    for (label, change) in changes {
        phase(r, prefix + label, stage, counts, points: points, change)
        r.record(prefix + label + "Parent", counts.parent)
    }
}

@MainActor
func probe_SwiftUI_Canvas_renders_after_change_read_inside(_ r: Recorder) {
    // First without any font registered, after what earlier work left on the run loop has run.
    wait()
    inner(r, "plain_", [])
    environment(r, "plain_", [], recordsSize: false)
    withFace(r) {
        inner(r, "", [(10, 10)])
        do {
            let hooks = Hooks()
            let counts = Counts()
            let stage = Stage(Owned(hooks: hooks, counts: counts), journal: Journal())
            defer { stage.close() }
            phase(r, "stateFirst", stage, counts) {}
            phase(r, "stateIdle", stage, counts) { wait() }
            r.record("stateHooked", hooks.change != nil)
            phase(r, "stateChanged", stage, counts) { hooks.change?() }
            phase(r, "stateSame", stage, counts) { hooks.change?() }
        }
        environment(r, "", [(10, 10), (30, 10)], recordsSize: true)
    }
}
