// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
}

private struct Marker: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            Color.clear
        }
    }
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
    guard UIFont(name: "LiberationSans", size: 17)?.fontName == "LiberationSans" else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    body()
}

@MainActor
private func label(_ journal: Journal, _ name: String, _ text: String) -> some View {
    Text(text)
        .font(.custom("LiberationSans", fixedSize: 17))
        .background { Marker(journal: journal, name: name) }
}

@MainActor
private func symbol(_ journal: Journal, _ name: String, _ systemName: String) -> some View {
    Button(action: {}) {
        Image(systemName: systemName)
            .background { Marker(journal: journal, name: name) }
    }
}

/// The window drawn at three pixels per point, as sRGB bytes.
private struct Drawing {
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        format.preferredRange = .standard
        let size = window.bounds.size
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width) * 3
        let height = Int(size.height) * 3
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        withExtendedLifetime(context) {}
    }

    // Whether the point is not the red backdrop's colour.
    func differs(_ x: Double, _ y: Double) -> Bool {
        let offset = min(max(Int(y * 3), 0), height - 1) * rowBytes + min(max(Int(x * 3), 0), width - 1) * 4
        let color = (0..<3).map { Double(bytes[offset + $0]) / 255 }
        return abs(color[0] - 1) + abs(color[1]) + abs(color[2]) > 0.15
    }

    // The first and last whole point of each shape crossed by a row, gaps of one point closed.
    func spans(row: Double) -> [[Double]] {
        var found: [[Int]] = []
        for point in 0...401 where differs(Double(point) + 0.5, row) {
            if let last = found.last, point - last[1] <= 2 {
                found[found.count - 1][1] = point
            } else {
                found.append([point, point])
            }
        }
        return found.map { [Double($0[0]), Double($0[1])] }
    }
}

// One screen with the items over a red backdrop: the labels' global frames and the ends of the shapes
// that the row at `row` crosses.
@MainActor
private func record<Items: ToolbarContent>(_ r: Recorder, _ phase: String, _ journal: Journal, row: Double,
                                           @ToolbarContentBuilder items: () -> Items) {
    let root = NavigationStack {
        Color(.sRGB, red: 1, green: 0, blue: 0)
            .ignoresSafeArea()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: items)
    }
    let controller = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    r.record(phase + "LabelFrames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
    guard let drawing = Drawing(window) else {
        r.record(phase + "DrawingAvailable", false)
        return
    }
    let spans = drawing.spans(row: row)
    r.record(phase + "ShapeSpans", spans, as: spans.isEmpty ? .value : .geometry)
}

@MainActor
func probe_SwiftUI_Toolbars_bottom_text_between_buttons_widths(_ r: Recorder) {
    withFace(r) {
        let shortJournal = Journal()
        record(r, "short", shortJournal, row: 822) {
            ToolbarItemGroup(placement: .bottomBar) {
                symbol(shortJournal, "before", "chevron.left")
                label(shortJournal, "title", "Status")
                symbol(shortJournal, "after", "person.3")
            }
        }
        let longJournal = Journal()
        record(r, "long", longJournal, row: 822) {
            ToolbarItemGroup(placement: .bottomBar) {
                symbol(longJournal, "before", "chevron.left")
                label(longJournal, "title", "A line of status text far too long for the bar it stands in")
                symbol(longJournal, "after", "person.3")
            }
        }
    }
}
