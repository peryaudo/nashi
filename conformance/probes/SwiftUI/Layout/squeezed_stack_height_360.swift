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
private let message = "Write the name your neighbors know you by, so that they can find you."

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

// The title, the message and the row of the card.
@MainActor
private var column: some View {
    VStack(spacing: 16) {
        Text("Join the reading room")
            .font(face(24))
            .measured("title")
        Text(message)
            .font(face(18))
            .multilineTextAlignment(.center)
            .measured("message")
        HStack(spacing: 8) {
            TextField("Name", text: .constant(""))
                .textFieldStyle(.roundedBorder)
                .measured("field")
            Button("Enter") {}
                .measured("button")
        }
        .font(face(17))
        .measured("row")
    }
}

@MainActor
private var card: some View {
    column
        .padding(16)
        .background(Color(UIColor.systemGray6))
        .measured("card")
        .padding(28)
        .measured("padded")
}

// A resizable picture, two flexible spacers and a padded card in a column 360 points high, and in one of 220, which is
// less than the padded card and the three gaps take.
@MainActor
func probe_SwiftUI_Layout_squeezed_stack_height_360(_ r: Recorder) {
    withFace(r) {
        for (height, label) in [(CGFloat(360), "frames"), (CGFloat(220), "belowMinimums")] {
            observe(r, VStack(spacing: 20) {
                Image(uiImage: picture())
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 240)
                    .measured("picture")
                Spacer(minLength: 0)
                card
                Spacer(minLength: 0)
            }
            .measured("stack")
            .frame(height: height), label: label)
        }
    }
}
