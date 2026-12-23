// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_offset_composed_character(_ r: Recorder) {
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
    for file in ["BIZUDGothic-Regular", "LiberationSans-Regular"] {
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
    func offsets(_ line: CTLine, _ key: String, _ indexes: [Int]) {
        for index in indexes {
            var secondary: CGFloat = -12345
            let primary = CTLineGetOffsetForStringIndex(line, index, &secondary)
            r.record(key + ".at" + String(index), [Double(primary), Double(secondary)], as: .geometry)
        }
    }
    guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let accent = makeLine("ae\u{301}b", biz20)
    describe(accent, "accent")
    offsets(accent, "accent", [0, 1, 2, 3, 4])
    let voiced = makeLine("か\u{3099}あ", biz20)
    describe(voiced, "voiced")
    offsets(voiced, "voiced", [0, 1, 2, 3])
    let selector = makeLine("\u{845B}\u{E0100}本", biz20)
    describe(selector, "selector")
    offsets(selector, "selector", [0, 1, 2, 3, 4])
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let softInside = makeLine("a\u{AD}b", lib16)
    describe(softInside, "softInside")
    offsets(softInside, "softInside", [0, 1, 2, 3])
    let softStart = makeLine("\u{AD}ab", lib16)
    describe(softStart, "softStart")
    offsets(softStart, "softStart", [0, 1, 2, 3])
    let zeroInside = makeLine("a\u{200B}b", lib16)
    describe(zeroInside, "zeroInside")
    offsets(zeroInside, "zeroInside", [0, 1, 2, 3])
    let zeroStart = makeLine("\u{200B}ab", lib16)
    describe(zeroStart, "zeroStart")
    offsets(zeroStart, "zeroStart", [0, 1, 2, 3])
    let joinerInside = makeLine("a\u{2060}b", lib16)
    describe(joinerInside, "joinerInside")
    offsets(joinerInside, "joinerInside", [0, 1, 2, 3])
    let joinerStart = makeLine("\u{2060}ab", lib16)
    describe(joinerStart, "joinerStart")
    offsets(joinerStart, "joinerStart", [0, 1, 2, 3])
    let markInside = makeLine("a\u{FEFF}b", lib16)
    describe(markInside, "markInside")
    offsets(markInside, "markInside", [0, 1, 2, 3])
    let markStart = makeLine("\u{FEFF}ab", lib16)
    describe(markStart, "markStart")
    offsets(markStart, "markStart", [0, 1, 2, 3])
    let softKana = makeLine("\u{65E5}\u{AD}\u{672C}", biz20)
    describe(softKana, "softKana")
    offsets(softKana, "softKana", [0, 1, 2, 3])
    let doubleStart = makeLine("\u{AD}\u{200B}ab", lib16)
    describe(doubleStart, "doubleStart")
    offsets(doubleStart, "doubleStart", [0, 1, 2, 3, 4])
    let softAlone = makeLine("\u{AD}", lib16)
    describe(softAlone, "softAlone")
    offsets(softAlone, "softAlone", [0, 1])
    let softPair = makeLine("A\u{AD}V", lib16)
    describe(softPair, "softPair")
    offsets(softPair, "softPair", [0, 1, 2, 3])
}
