// SPDX-License-Identifier: Apache-2.0
// U17: emphasized and strongly emphasized runs.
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
func probe_SwiftUI_TextContents_attributed_intent_emphasis(_ r: Recorder) {
    withFaces(r) {
        func with(_ intent: InlinePresentationIntent) -> AttributedString {
            attributed("Wave mill") { $0.inlinePresentationIntent = intent }
        }
        let plain = Text(verbatim: "Wave mill")
        let candidates = [plain, plain.bold(), plain.italic(), plain.bold().italic(),
                          plain.font(.system(size: 20, design: .monospaced)), plain.font(.system(size: 20))]
        match(r, "emphasized", Text(with(.emphasized)), candidates)
        match(r, "strong", Text(with(.stronglyEmphasized)), candidates)
        match(r, "both", Text(with([.emphasized, .stronglyEmphasized])), candidates)
        match(r, "code", Text(with(.code)), candidates)
        r.record("codeLarge", sizeOf(Text(with(.code)).font(face(liberation, 40))), as: .geometry)
        r.record("plainLarge", sizeOf(plain.font(face(liberation, 40))), as: .geometry)
        // A code run of ten m: a tenth of its width is the advance. Beside it, the metrics of candidate faces.
        let code = attributed("mmmmmmmmmm") { $0.inlinePresentationIntent = .code }
        for (key, size) in [("20", CGFloat(20)), ("40", CGFloat(40))] {
            let inCustom = sizeOf(Text(code).font(face(liberation, size)))
            let inSystem = sizeOf(Text(code).font(.system(size: size)))
            r.record("codeCustom" + key, inCustom, as: .geometry)
            r.record("codeSystem" + key, inSystem, as: .geometry)
            let system = UIFont.monospacedSystemFont(ofSize: size, weight: .regular)
            let fonts = [CTFontCreateWithName(system.fontName as CFString, size, nil),
                         CTFontCreateWithName("Menlo-Regular" as CFString, size, nil),
                         CTFontCreateWithName("Courier" as CFString, size, nil)]
            r.record("monospacedSystem" + key + ".name", system.fontName)
            r.record("monospacedSystem" + key + ".metrics", [system.ascender, system.descender, system.leading], as: .geometry)
            for (index, font) in fonts.enumerated() {
                var character: [UniChar] = [0x6D]
                var glyph: [CGGlyph] = [0]
                _ = CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
                var advance = CGSize.zero
                _ = CTFontGetAdvancesForGlyphs(font, .horizontal, &glyph, &advance, 1)
                let candidate = "candidate" + key + "." + String(index)
                r.record(candidate + ".name", CTFontCopyPostScriptName(font) as String)
                r.record(candidate + ".metrics", [CTFontGetAscent(font), CTFontGetDescent(font), CTFontGetLeading(font), advance.width], as: .geometry)
                r.record(candidate + ".size", sizeOf(Text(verbatim: "mmmmmmmmmm").font(face(CTFontCopyPostScriptName(font) as String, size))), as: .geometry)
            }
            let monospaced = Text(verbatim: "mmmmmmmmmm").font(.system(size: size, design: .monospaced))
            r.record("designMonospaced" + key + ".size", sizeOf(monospaced), as: .geometry)
        }
    }
}
