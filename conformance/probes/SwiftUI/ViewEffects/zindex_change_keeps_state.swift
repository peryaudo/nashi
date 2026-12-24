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
    var counts: [String: Int] = [:]
    var events: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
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

private func box(_ color: Color, _ width: CGFloat, _ height: CGFloat) -> some View {
    color.frame(width: width, height: height)
}

// Points are in the coordinates of the hosting view, at one pixel per point.
@MainActor
private func capturePixels(_ r: Recorder, _ key: String, _ view: UIView, _ points: [(Int, Int)]) {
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
        r.record(key + "Available", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let values = points.map { x, y -> [Double] in
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record(key, values, as: .sample)
    withExtendedLifetime(context) {}
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(), steps: Int = 0,
                              direction: LayoutDirection = .leftToRight, points: [(Int, Int)] = []) {
    let host = UIHostingController(rootView: root
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
        .environment(\.layoutDirection, direction)
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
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
        let label = "step" + String(step)
        if journal.frames.isEmpty { r.record(label + "Frames", journal.frames) }
        else { r.record(label + "Frames", journal.frames, as: .geometry) }
        if !journal.counts.isEmpty { r.record(label + "Counts", journal.counts) }
        if !journal.events.isEmpty { r.record(label + "Events", journal.events) }
        if !points.isEmpty { capturePixels(r, label + "Samples", host.view, points) }
    }
}

private struct Leaf: View {
    let journal: Journal
    let name: String
    let color: Color
    @State private var side: CGFloat = 40
    var body: some View {
        journal.counts[name, default: 0] += 1
        return box(color, side, side).measured(name)
            .onAppear {
                journal.events[name + "Appear", default: 0] += 1
                side = 60
            }
            .onDisappear { journal.events[name + "Disappear", default: 0] += 1 }
    }
}

private struct Root: View {
    let journal: Journal
    @State private var raised = false
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { raised.toggle() }
        return ZStack {
            Leaf(journal: journal, name: "first", color: paint(0.2, 0.6, 0.4)).zIndex(raised ? 1 : -1)
            Leaf(journal: journal, name: "second", color: paint(0.6, 0.1, 0.5))
        }.padding(.leading, 60).padding(.top, 100)
    }
}

@MainActor
func probe_SwiftUI_ViewEffects_zindex_change_keeps_state(_ r: Recorder) {
    let journal = Journal()
    observe(r, Root(journal: journal), journal: journal, steps: 2, points: [(90, 130)])
}
