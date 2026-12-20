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

private struct Leaf: View {
    let journal: Journal
    var body: some View {
        journal.counts["leaf", default: 0] += 1
        return Color(UIColor.red).frame(width: 80, height: 80).measured("inside")
    }
}

@MainActor
private func sampleEdge(_ r: Recorder, _ label: String, _ view: UIView, _ journal: Journal, radius: Int) {
    guard let frame = journal.frames["inside"] else {
        r.record(label + "EdgeAvailable", false)
        return
    }
    let edge = Int(frame[0])
    let y = Int(frame[1] + frame[3] / 2)
    let offsets = Array((-3 * radius)...(3 * radius))
    r.record(label + "Offsets", offsets)
    let points = offsets.map { (edge + $0, y) } + [(Int(frame[0] + frame[2] / 2), y)]
    capturePixels(r, label, view, points: points)
}

private struct Changing: View {
    let journal: Journal
    @State private var step = 0
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { step += 1 }
        let radius: CGFloat = step == 0 ? 1 : step == 1 ? 4 : 10
        return Leaf(journal: journal)
            .blur(radius: radius).measured("outside")
            .frame(width: 160, height: 160)
            .background(Color(UIColor.blue)).measured("canvas")
    }
}

@MainActor
func probe_SwiftUI_EnvironmentTraits_blur_update_positive(_ r: Recorder) {
    let journal = Journal()
    observe(r, Changing(journal: journal), journal: journal, steps: 2) {
        sampleEdge(r, $0, $1, $2, radius: $0 == "step0" ? 1 : $0 == "step1" ? 4 : 10)
    }
}
