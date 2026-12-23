// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_carets_two_part_ligature(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if manager.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        return nil
    }
    var registered: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    for file in ["BIZUDGothic-Regular"] {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    func checkedFont(_ name: String, _ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let actual = CTFontCopyPostScriptName(font) as String
        if actual != name { r.record("testFontAvailable." + name, actual) }
        return actual == name ? font : nil
    }
    func makeLine(_ text: String, _ font: CTFont) -> CTLine {
        CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString)
    }
    func describe(_ line: CTLine, _ key: String) {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(line)
        let height = Double(ascent + descent + leading)
        r.record(key + ".metrics", [Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(key + ".glyphs", CTLineGetGlyphCount(line))
        r.record(key + ".measure", text: TextMeasurement(lines: [
            .init(location: range.location, length: range.length, width: width, height: height)
        ], width: width, height: height))
    }
    func carets(_ line: CTLine, _ key: String, stopAt: Int = 0) {
        var offsets: [Double] = []
        var calls: [[Int]] = []
        var entries: [Bool] = []
        CTLineEnumerateCaretOffsets(line) { offset, index, isLeading, stop in
            offsets.append(offset)
            calls.append([index, isLeading ? 1 : 0])
            entries.append(stop.pointee)
            if calls.count == stopAt { stop.pointee = true }
        }
        r.record(key + ".count", calls.count)
        r.record(key + ".calls", calls)
        r.record(key + ".stopOnEntry", entries)
        if !offsets.isEmpty { r.record(key + ".offsets", offsets, as: .geometry) }
    }
    guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let kana = makeLine("か\u{309A}あ", biz20)
    describe(kana, "kana")
    carets(kana, "kana")
    let ash = makeLine("\u{E6}\u{301}b", biz20)
    describe(ash, "ash")
    carets(ash, "ash")
    let tones = makeLine("a\u{2E5}\u{2E9}b", biz20)
    describe(tones, "tones")
    carets(tones, "tones")
}
