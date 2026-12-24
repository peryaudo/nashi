// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { $0 + $1 })
    }
}

private struct Order: PreferenceKey {
    static let defaultValue: [String] = []
    static func reduce(value: inout [String], nextValue: () -> [String]) {
        value += nextValue()
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var events: [String] = []
    var advance: (() -> Void)?
    let paths = PathJournal()
}

private final class PathJournal: @unchecked Sendable {
    private let lock = NSLock()
    private var rectangles: Set<[Double]> = []

    func append(_ rect: CGRect) {
        lock.lock()
        defer { lock.unlock() }
        rectangles.insert([Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)])
    }

    func take() -> [[Double]] {
        lock.lock()
        defer { lock.unlock() }
        let sorted = rectangles.sorted { $0.lexicographicallyPrecedes($1) }
        rectangles.removeAll()
        return sorted
    }
}

@MainActor
private final class Model: ObservableObject {
    @Published var step = 0
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

private let blue = paint(0.1, 0.2, 0.8)
private let red = paint(0.8, 0.1, 0.1)
private let green = paint(0.1, 0.7, 0.1)
private let gray = paint(0.5, 0.5, 0.5)

@MainActor
private func block(_ name: String, _ color: Color, _ width: CGFloat, _ height: CGFloat) -> some View {
    color.frame(width: width, height: height).measured(name)
}

// Points in `points` are relative to the top left of each cell; `absolute` ones are in the window.
@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView, cells: [String],
                           frames: [String: [Double]], points: [(Int, Int)], absolute: [(Int, Int)]) {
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
    func sample(_ x: Int, _ y: Int) -> [Double] {
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    for name in cells {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let x = Int(frame[0].rounded(.down))
        let y = Int(frame[1].rounded(.down))
        r.record(label + "Samples_" + name, points.map { sample(x + $0.0, y + $0.1) }, as: .sample)
    }
    if !absolute.isEmpty {
        r.record(label + "Window", absolute.map { sample($0.0, $0.1) }, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V, journal: Journal = Journal(),
                              cells: [String] = [], points: [(Int, Int)] = [],
                              absolute: [(Int, Int)] = [],
                              scheme: UIUserInterfaceStyle = .light, steps: Int = 0) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = scheme
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0...steps {
        if step > 0 { journal.advance?() }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        let phase = steps == 0 ? label : label + "Step" + String(step)
        if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
        else { r.record(phase + "Frames", journal.frames, as: .geometry) }
        if !journal.counts.isEmpty { r.record(phase + "Counts", journal.counts) }
        if !journal.events.isEmpty { r.record(phase + "Events", journal.events) }
        let rects = journal.paths.take()
        if !rects.isEmpty { r.record(phase + "PathRects", rects, as: .geometry) }
        r.snapshotCurrent(phase + "Tree", host.view)
        if !cells.isEmpty || !absolute.isEmpty {
            capturePixels(r, phase, host.view, cells: cells, frames: journal.frames,
                          points: points, absolute: absolute)
        }
    }
}

private struct Base: View {
    let journal: Journal
    let width: CGFloat
    var body: some View {
        journal.counts["base", default: 0] += 1
        return blue.frame(width: width, height: 40).measured("base")
    }
}

private struct Layer: View {
    let journal: Journal
    let value: Int
    @State private var appeared = false
    var body: some View {
        journal.counts["layer", default: 0] += 1
        return red.frame(width: 10 + CGFloat(value) * 5, height: 10)
            .measured(appeared ? "layerKept" : "layerFresh")
            .onAppear {
                journal.counts["appear", default: 0] += 1
                appeared = true
            }
    }
}

private struct Host: View {
    @ObservedObject var model: Model
    let journal: Journal
    let changesLayer: Bool
    var body: some View {
        Base(journal: journal, width: changesLayer ? 60 : 60 + CGFloat(model.step) * 30)
            .overlay(alignment: .topTrailing) {
                Layer(journal: journal, value: changesLayer ? model.step : 0)
            }
    }
}

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_closure_input_updates(_ r: Recorder) {
    for changesLayer in [false, true] {
        let journal = Journal()
        let model = Model()
        journal.advance = { model.step += 1 }
        observe(r, changesLayer ? "layerInput" : "baseInput",
                Host(model: model, journal: journal, changesLayer: changesLayer),
                journal: journal, steps: 2)
    }
}
