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

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, label: String) {
    let journal = Journal()
    let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record(label, journal.frames, as: .geometry)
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
private let sentence = "The reading room opens early on weekdays and stays open late into the evening, so bring a book, a notebook or a friend and take whichever seat by the tall windows you like best."

@MainActor
private func picture() -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let size = CGSize(width: 600, height: 300)
    return UIGraphicsImageRenderer(size: size, format: format).image { context in
        UIColor.systemTeal.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

// A wide picture, a spacer and a long sentence in a row.
@MainActor
func probe_SwiftUI_Layout_squeezed_row_picture_and_text(_ r: Recorder) {
    withFace(r) {
        observe(r, HStack(spacing: 8) {
            Image(uiImage: picture())
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: 240)
                .measured("picture")
            Spacer(minLength: 0)
            Text(sentence)
                .font(face(18))
                .measured("text")
        }
        .measured("stack")
        .frame(width: 360, height: 200), label: "frames")
    }
}
