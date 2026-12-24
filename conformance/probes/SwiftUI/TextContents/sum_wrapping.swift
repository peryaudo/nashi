// SPDX-License-Identifier: Apache-2.0
// U33: a sum of three texts that wraps, against one string.
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private let liberation = "LiberationSans"
private let biz = "BIZUDGothic-Regular"
private let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)

@MainActor
private func withFaces(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var registered: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    for name in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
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
        guard let found = url else { r.record("testFontAvailable", false); return }
        if CTFontManagerRegisterFontsForURL(found as CFURL, .process, nil) { registered.append(found) }
    }
    guard UIFont(name: liberation, size: 20)?.fontName == liberation, UIFont(name: biz, size: 20)?.fontName == biz else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    body()
}

private func face(_ name: String = liberation, _ size: CGFloat = 20) -> Font {
    .custom(name, fixedSize: size)
}

// Runs the body with the process's default time zone set, and restores it.
@MainActor
private func inZone<T>(_ zone: String, _ body: () -> T) -> T {
    let previous = NSTimeZone.default
    NSTimeZone.default = TimeZone(identifier: zone)!
    defer { NSTimeZone.default = previous }
    return body()
}

@MainActor
private func sizeOf<V: View>(_ view: V, locale: String = "en_US", zone: String = "UTC", offered: CGFloat? = nil) -> CGSize {
    inZone(zone) {
        let styled = view.environment(\.locale, Locale(identifier: locale))
        let proposal = offered.map { CGSize(width: $0, height: 2000) } ?? CGSize(width: 10000, height: 10000)
        return UIHostingController(rootView: styled).sizeThatFits(in: proposal)
    }
}

// Records, in each face, the size of the subject, of every candidate, and the candidates of equal size.
@MainActor
private func match(_ r: Recorder, _ key: String, _ subject: Text, _ candidates: [Text], locale: String = "en_US",
                   zone: String = "UTC", faces: [String] = [liberation, biz]) {
    for (index, name) in faces.enumerated() {
        let size = sizeOf(subject.font(face(name)), locale: locale, zone: zone)
        let others = candidates.map { sizeOf($0.font(face(name)), locale: locale, zone: zone) }
        let equal = others.indices.filter { abs(others[$0].width - size.width) < 0.01 && abs(others[$0].height - size.height) < 0.01 }
        let prefix = key + "." + String(index)
        r.record(prefix + ".size", size, as: .geometry)
        if !others.isEmpty {
            r.record(prefix + ".candidates", others, as: .geometry)
            r.record(prefix + ".matches", Array(equal))
        }
    }
}

private func words(_ strings: [String]) -> [Text] {
    strings.map { Text(verbatim: $0) }
}

@MainActor
private func withTables(_ tables: [String: [String: String]], _ body: (Bundle) -> Void) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    try! manager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }
    let info = ["CFBundleDevelopmentRegion": "en"]
    try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        .write(to: directory.appendingPathComponent("Info.plist"))
    for (path, values) in tables.sorted(by: { $0.key < $1.key }) {
        let file = directory.appendingPathComponent(path)
        try! manager.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! PropertyListSerialization.data(fromPropertyList: values, format: .xml, options: 0).write(to: file)
    }
    body(Bundle(path: directory.path)!)
}

@MainActor
private func mounted<V: View>(_ root: V, size: CGSize, _ body: (UIWindow, UIView) -> Void) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: CGRect(origin: .zero, size: size))
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    body(window, host.view)
}

// Draws the content at the top left of a clear canvas, one pixel a point, and returns its RGBA bytes.
@MainActor
private func pixels<V: View>(_ content: V, width: Int, height: Int, _ body: (@escaping (Int, Int) -> [Double]) -> Void) {
    let root = content
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.colorScheme, .light)
        .frame(width: CGFloat(width), height: CGFloat(height), alignment: .topLeading)
        .ignoresSafeArea()
    mounted(root, size: CGSize(width: width, height: height)) { _, view in
        view.backgroundColor = .clear
        view.layoutIfNeeded()
        let info = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info)!
        context.clear(CGRect(x: 0, y: 0, width: width, height: height))
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        view.layer.render(in: context)
        let data = context.data!
        let stride = context.bytesPerRow
        withExtendedLifetime(context) {
            body { x, y in
                let bytes = data.advanced(by: y * stride + x * 4).assumingMemoryBound(to: UInt8.self)
                return (0..<4).map { Double(bytes[$0]) / 255 }
            }
        }
    }
}

// The rows of a column that are more than half covered, and the color of the middle one of them.
@MainActor
private func column<V: View>(_ r: Recorder, _ key: String, _ content: V, x: Int, height: Int = 36, width: Int = 240) {
    pixels(content, width: width, height: height) { pixel in
        let rows = (0..<height).filter { pixel(x, $0)[3] > 0.5 }
        r.record(key + ".rows", rows)
        if !rows.isEmpty { r.record(key + ".color", pixel(x, rows[rows.count / 2]), as: .sample) }
    }
}

// The runs of covered columns of one row, as first and last column.
@MainActor
private func runs(_ r: Recorder, _ key: String, _ pixel: (Int, Int) -> [Double], y: Int, width: Int) {
    var found: [[Int]] = []
    for x in 0..<width where pixel(x, y)[3] > 0.5 {
        if let last = found.last, last[1] == x - 1 { found[found.count - 1][1] = x }
        else { found.append([x, x]) }
    }
    r.record(key, found)
}

// The title a navigation bar holds for a text, and the strings of the labels in the bar.
@MainActor
private func titled(_ r: Recorder, _ key: String, _ text: Text, locale: String = "en_US") {
    let root = NavigationStack { Color.clear.navigationTitle("\(text)") }
        .environment(\.locale, Locale(identifier: locale))
    let previous = NSTimeZone.default
    NSTimeZone.default = TimeZone(identifier: "UTC")!
    defer { NSTimeZone.default = previous }
    mounted(root, size: UIScreen.main.bounds.size) { _, view in
        var pending: [UIView] = [view]
        var title = "<no bar>"
        var labels: [String] = []
        while let next = pending.popLast() {
            if let bar = next as? UINavigationBar {
                title = bar.topItem?.title ?? "<nil>"
                var inner: [UIView] = [bar]
                while let child = inner.popLast() {
                    if let label = child as? UILabel, let string = label.text, !labels.contains(string) { labels.append(string) }
                    inner.append(contentsOf: child.subviews)
                }
            }
            pending.append(contentsOf: next.subviews)
        }
        r.record(key + ".title", title)
        r.record(key + ".labels", labels.sorted())
    }
}

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]])
            }
        }
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var bodies = 0
    var advance: (() -> Void)?
}

private func attributed(_ string: String, _ change: (inout AttributedString) -> Void = { _ in }) -> AttributedString {
    var result = AttributedString(string)
    change(&result)
    return result
}

@MainActor
func probe_SwiftUI_TextContents_sum_wrapping(_ r: Recorder) {
    withFaces(r) {
        let sum = Text(verbatim: "AV mill wa") + Text(verbatim: "ve on the hi") + Text(verbatim: "ll")
        let whole = Text(verbatim: "AV mill wave on the hill")
        for width in [60.0, 110.0, 150.0] {
            r.record("width" + String(Int(width)), [sizeOf(sum.font(face()), offered: width), sizeOf(whole.font(face()), offered: width)], as: .geometry)
        }
        // Words alternate red and blue behind clear glyphs and spaces are green; each new row pattern is a line.
        @MainActor func lines(_ key: String, _ string: String, _ width: CGFloat) {
            let colors = [Color(.sRGB, red: 1, green: 0, blue: 0, opacity: 1), Color(.sRGB, red: 0, green: 0, blue: 1, opacity: 1)]
            let green = Color(.sRGB, red: 0, green: 1, blue: 0, opacity: 1)
            var painted = AttributedString()
            for (index, word) in string.split(separator: " ").enumerated() {
                if index > 0 { painted.append(attributed(" ") { $0.backgroundColor = green }) }
                painted.append(attributed(String(word)) { $0.backgroundColor = colors[index % 2] })
            }
            painted.foregroundColor = Color.clear
            pixels(Text(painted).font(face()).frame(width: width, alignment: .leading), width: 200, height: 192) { pixel in
                var found: [[[Int]]] = []
                var tops: [Int] = []
                var previous: [[Int]] = []
                for y in 0..<192 {
                    var row: [[Int]] = []
                    for x in 0..<200 {
                        let rgba = pixel(x, y)
                        guard rgba[3] > 0.5 else { continue }
                        let color = rgba[0] > 0.5 ? 0 : rgba[2] > 0.5 ? 1 : 2
                        if let last = row.last, last[1] == x - 1, last[2] == color { row[row.count - 1][1] = x }
                        else { row.append([x, x, color]) }
                    }
                    if !row.isEmpty && row != previous { found.append(row); tops.append(y) }
                    previous = row
                }
                r.record(key + ".tops", tops)
                r.record(key + ".runs", found)
            }
            r.record(key + ".size", sizeOf(Text(verbatim: string).font(face()), offered: width), as: .geometry)
        }
        for (index, string) in ["AV mill wave on the hill", "mmmm i mmmm ii", "aaa bb c dddd ee f", "i mmmm ii mmm i"].enumerated() {
            lines("lines" + String(index) + ".60", string, 60)
            lines("lines" + String(index) + ".110", string, 110)
        }
        r.record("kerningPair", [sizeOf((Text(verbatim: "A") + Text(verbatim: "V")).font(face(liberation, 60))),
                                 sizeOf(Text(verbatim: "AV").font(face(liberation, 60))),
                                 sizeOf(Text(verbatim: "A").font(face(liberation, 60))),
                                 sizeOf(Text(verbatim: "V").font(face(liberation, 60)))], as: .geometry)
    }
}
