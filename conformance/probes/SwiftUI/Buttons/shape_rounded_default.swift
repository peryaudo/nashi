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
    var values: [String: String] = [:]
    var log: [String] = []
    var advance: (() -> Void)?
    var fire: (() -> Void)?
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

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

// A sample point: a fraction of the measured frame's side plus an offset in points.
private struct Spot {
    let fx: Double, ox: Double, fy: Double, oy: Double
    static let middle = Spot(fx: 0.5, ox: 0, fy: 0.5, oy: 0)
    static let leadingInset = Spot(fx: 0, ox: 4, fy: 0.5, oy: 0)
}

@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           cells: [(String, [Spot])], frames: [String: [Double]]) {
    if cells.isEmpty { return }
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
    for (name, spots) in cells {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let values = spots.map { spot -> [Double] in
            let x = Int((frame[0] + spot.fx * frame[2] + spot.ox).rounded(.down))
            let y = Int((frame[1] + spot.fy * frame[3] + spot.oy).rounded(.down))
            guard x >= 0, x < width, y >= 0, y < height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(label + "Samples_" + name, values, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(),
                              cells: [(String, [Spot])] = [], steps: Int = 0,
                              dark: Bool = false) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = dark ? .dark : .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
        journal.fire = nil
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
        if !journal.values.isEmpty { r.record(label + "Values", journal.values) }
        if !journal.log.isEmpty { r.record(label + "Log", journal.log) }
        capturePixels(r, label, host.view, cells: cells, frames: journal.frames)
    }
}

private let corners: [Spot] = [1.0, 3.0, 5.0, 9.0].flatMap { d in
    [Spot(fx: 0, ox: d, fy: 0, oy: d), Spot(fx: 1, ox: -d - 1, fy: 1, oy: -d - 1)]
} + [Spot(fx: 0, ox: 1, fy: 0.5, oy: 0), Spot(fx: 0.5, ox: 0, fy: 0, oy: 1)]

// For pixel rows of a picture at three pixels per point, the distance from the frame's leading
// edge to the platter, taken from how much of each pixel the fill covers. The fill has no red.
@MainActor
private func leadingEdges<V: View>(_ r: Recorder, _ root: V, names: [String]) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let size = host.view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        _ = host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * 3
    let height = Int(size.height) * 3
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record("edgePixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    r.record("edgeFrames", journal.frames, as: .geometry)
    for name in names {
        guard let frame = journal.frames[name] else {
            r.record("edgeMissing_" + name, true)
            continue
        }
        let left = Int((frame[0] * 3).rounded())
        let top = Int((frame[1] * 3).rounded())
        let edges = [0, 1, 3, 6, 12].map { row -> Double in
            var uncovered = 0.0
            for x in left..<(left + 90) {
                uncovered += Double(bytes[(top + row) * context.bytesPerRow + x * 4]) / 255
            }
            return uncovered / 3
        }
        r.record("edges_" + name, edges, as: .geometry)
    }
    withExtendedLifetime(context) {}
}

@MainActor
func probe_SwiftUI_Buttons_shape_rounded_default(_ r: Recorder) {
    observe(r, VStack(spacing: 12) {
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }.buttonBorderShape(.roundedRectangle).measured("regularOne")
        Button(action: {}) { Color.clear.frame(width: 90, height: 60) }.buttonBorderShape(.roundedRectangle).controlSize(.large).measured("largeOne")
    }.buttonStyle(.borderedProminent), cells: ["regularOne", "largeOne"].map { ($0, corners) })
    leadingEdges(r, VStack(spacing: 8) {
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle).controlSize(.mini).measured("mini")
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle).controlSize(.small).measured("small")
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle).controlSize(.regular).measured("regular")
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle).controlSize(.large).measured("large")
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle).controlSize(.extraLarge).measured("extraLarge")
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle(radius: 8)).measured("radius8")
        Button(action: {}) { Color.clear.frame(width: 90, height: 30) }
            .buttonBorderShape(.roundedRectangle(radius: 14)).measured("radius14")
    }.buttonStyle(.borderedProminent),
    names: ["mini", "small", "regular", "large", "extraLarge", "radius8", "radius14"])
}
