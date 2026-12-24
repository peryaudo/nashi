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
                              dark: Bool = false, prefix: String = "",
                              lastDrawnStep: Int = .max) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { if !$0.isEmpty { journal.frames = $0 } })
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
        let label = prefix + "step" + String(step)
        if step > lastDrawnStep {
            // During a push only what was called is recorded.
            r.record(label + "Log", journal.log)
            continue
        }
        if journal.frames.isEmpty { r.record(label + "Frames", journal.frames) }
        else { r.record(label + "Frames", journal.frames, as: .geometry) }
        if !journal.counts.isEmpty { r.record(label + "Counts", journal.counts) }
        if !journal.values.isEmpty { r.record(label + "Values", journal.values) }
        if !journal.log.isEmpty { r.record(label + "Log", journal.log) }
        capturePixels(r, label, host.view, cells: cells, frames: journal.frames)
    }
}

private struct Named: ButtonStyle {
    let tag: String
    let width: CGFloat
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(.horizontal, width).measured(tag)
    }
}

private struct PrimitiveNamed: PrimitiveButtonStyle {
    let tag: String
    let width: CGFloat
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(.horizontal, width).measured(tag)
    }
}

private struct LinkStyle: ButtonStyle {
    let journal: Journal
    func makeBody(configuration: Configuration) -> some View {
        journal.values["custom"] = String(configuration.isPressed) + " " + String(configuration.role == nil)
        return configuration.label.padding(.horizontal, 13)
    }
}

private struct LinkTrigger: PrimitiveButtonStyle {
    let journal: Journal
    func makeBody(configuration: Configuration) -> some View {
        journal.values["primitive"] = String(configuration.role == nil)
        journal.fire = { configuration.trigger() }
        return configuration.label.padding(.horizontal, 17)
    }
}

private struct Links: View {
    let journal: Journal
    private var target: some View {
        Color.white.onAppear { journal.log.append("pushed") }
    }
    private var chip: some View {
        Rectangle().frame(width: 40, height: 20)
    }
    var body: some View {
        journal.advance = { journal.fire?() }
        return NavigationStack {
            VStack(spacing: 20) {
                NavigationLink { target } label: { chip }.measured("unstyledLink")
                NavigationLink { target } label: { chip }.buttonStyle(.plain).measured("plainLink")
                NavigationLink { target } label: { chip }.buttonStyle(.bordered).measured("borderedLink")
                NavigationLink { target } label: { chip }.buttonStyle(.borderedProminent).measured("prominentLink")
                NavigationLink { target } label: { chip }.buttonStyle(LinkStyle(journal: journal)).measured("customLink")
                NavigationLink { target } label: { chip }.buttonStyle(LinkTrigger(journal: journal)).measured("primitiveLink")
            }
            .onPreferenceChange(Frames.self) { journal.frames = $0 }
        }
    }
}

@MainActor
func probe_SwiftUI_Buttons_style_on_button_itself(_ r: Recorder) {
    observe(r, VStack(spacing: 20) {
        Button(action: {}) { Color.red.frame(width: 40, height: 20) }
            .buttonStyle(Named(tag: "direct", width: 5)).measured("directButton")
        Button(action: {}) { Color.red.frame(width: 40, height: 20) }.measured("inheritedButton")
    }.buttonStyle(Named(tag: "container", width: 23)))
    let links = Journal()
    observe(r, Links(journal: links), journal: links,
            cells: ["unstyledLink", "plainLink", "borderedLink", "prominentLink", "customLink", "primitiveLink"]
                .map { ($0, [Spot.middle, .leadingInset]) },
            steps: 1, prefix: "link_", lastDrawnStep: 0)
}
