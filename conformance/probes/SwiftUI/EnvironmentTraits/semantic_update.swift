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
    var readings: [String: String] = [:]
    var advance: (() -> Void)?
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

private struct Counted<Content: View>: View {
    let journal: Journal
    let name: String
    let content: Content
    var body: some View {
        journal.counts[name, default: 0] += 1
        return content
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal,
                              steps: Int = 0,
                              draw: ((String, UIView, Journal) -> Void)? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root",
        content: root.environment(\.locale, Locale(identifier: "en_US")))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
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
        r.record(label + "Counts", journal.counts)
        r.record(label + "Readings", journal.readings)
        r.record(label + "Frames", journal.frames, as: .geometry)
        r.snapshotCurrent(label + "Tree", host.view)
        draw?(label, host.view, journal)
    }
}

@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           points: [(Int, Int)]) {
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
    let values = points.map { x, y -> [Int] in
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Int(bytes[offset + $0]) }
    }
    withExtendedLifetime(context) {}
    r.record(label + "RGBA", values)
}

private struct Swatches: View {
    let journal: Journal
    var body: some View {
        journal.counts["swatches", default: 0] += 1
        return HStack(spacing: 0) {
            Color(UIColor.systemBackground).frame(width: 60, height: 60).measured("background")
            Color(UIColor.tertiarySystemBackground).frame(width: 60, height: 60).measured("tertiary")
            Color(UIColor.separator).frame(width: 60, height: 60).measured("separator")
        }.background(Color(UIColor.white))
    }
}

@MainActor
private func sampleSwatches(_ r: Recorder, _ label: String, _ view: UIView, _ journal: Journal) {
    let keys = ["background", "tertiary", "separator"]
    let points = keys.compactMap { key -> (Int, Int)? in
        guard let frame = journal.frames[key] else { return nil }
        return (Int(frame[0] + frame[2] / 2), Int(frame[1] + frame[3] / 2))
    }
    r.record(label + "SampleKeys", keys.filter { journal.frames[$0] != nil })
    capturePixels(r, label, view, points: points)
}

private struct Changing: View {
    let journal: Journal
    @State private var dark = false
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { dark.toggle() }
        return Swatches(journal: journal).colorScheme(dark ? .dark : .light)
    }
}

@MainActor
func probe_SwiftUI_EnvironmentTraits_semantic_update(_ r: Recorder) {
    let journal = Journal()
    observe(r, Changing(journal: journal), journal: journal, steps: 2) {
        sampleSwatches(r, $0, $1, $2)
    }
}
