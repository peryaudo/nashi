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
    var counts: [String: Int] = [:]
    var values: [String: String] = [:]
    var log: [String] = []
    var advance: (() -> Void)?
    var fire: (() -> Void)?
    var fires: [String: () -> Void] = [:]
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
        journal.fires = [:]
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

@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "BIZUDGothic-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

private let face = Font.custom("BIZUDGothic-Regular", fixedSize: 20)

private struct Firing: PrimitiveButtonStyle {
    let journal: Journal
    let key: String
    func makeBody(configuration: Configuration) -> some View {
        journal.values[key] = configuration.role == nil ? "none"
            : (configuration.role == .cancel ? "cancel" : (configuration.role == .destructive ? "destructive" : "other"))
        journal.fires[key] = { configuration.trigger() }
        return configuration.label.background(Color.clear)
    }
}

private struct Panel: View {
    let journal: Journal
    let disabled: Bool
    var body: some View {
        journal.advance = {
            for key in journal.fires.keys.sorted() { journal.fires[key]?() }
        }
        return VStack(spacing: 8) {
            Button("Share", systemImage: "square.and.arrow.up") { journal.counts["imageKey", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "imageKey")).measured("imageKey")
            Button(String("Share"), systemImage: "square.and.arrow.up") { journal.counts["imageString", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "imageString")).measured("imageString")
            Button(LocalizedStringResource("Share", locale: Locale(identifier: "en_US")), systemImage: "square.and.arrow.up") { journal.counts["imageResource", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "imageResource")).measured("imageResource")
            Button(LocalizedStringResource("Share", locale: Locale(identifier: "en_US"))) { journal.counts["textResource", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "textResource")).measured("textResource")
            Button("Share", systemImage: "square.and.arrow.up", role: nil) { journal.counts["imageKeyRole", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "imageKeyRole")).measured("imageKeyRole")
            Button(String("Share"), systemImage: "square.and.arrow.up", role: .destructive) { journal.counts["imageStringRole", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "imageStringRole")).measured("imageStringRole")
            Button(LocalizedStringResource("Share", locale: Locale(identifier: "en_US")), systemImage: "square.and.arrow.up", role: .cancel) { journal.counts["imageResourceRole", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "imageResourceRole")).measured("imageResourceRole")
            Button(LocalizedStringResource("Share", locale: Locale(identifier: "en_US")), role: .destructive) { journal.counts["textResourceRole", default: 0] += 1 }
                .buttonStyle(Firing(journal: journal, key: "textResourceRole")).measured("textResourceRole")
        }
        .disabled(disabled)
    }
}

@MainActor
func probe_SwiftUI_Buttons_image_forms_trigger_disabled(_ r: Recorder) {
    withFace(r) {
        let journal = Journal()
        observe(r, Panel(journal: journal, disabled: true).font(face), journal: journal, steps: 1)
    }
}
