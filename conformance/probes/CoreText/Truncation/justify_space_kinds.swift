// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_justify_space_kinds(_ r: Recorder) {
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
    func attributed(_ text: String, _ font: CTFont) -> CFAttributedString {
        NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
    }
    func makeLine(_ text: String, _ font: CTFont) -> CTLine {
        CTLineCreateWithAttributedString(attributed(text, font))
    }
    func measured(_ line: CTLine) -> Double {
        CTLineGetTypographicBounds(line, nil, nil, nil)
    }
    func numbers(_ key: String, _ values: [Double]) {
        if values.allSatisfy({ $0.isFinite }) {
            r.record(key, values, as: .geometry)
        } else {
            r.record(key, values.map { "\($0)" })
        }
    }
    func describe(_ line: CTLine, _ key: String) {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(line)
        numbers(key + ".metrics", [width, Double(ascent), Double(descent), Double(leading), CTLineGetTrailingWhitespaceWidth(line)])
        r.record(key + ".range", [range.location, range.length])
        r.record(key + ".glyphs", CTLineGetGlyphCount(line))
        var offsets: [Double] = []
        var calls: [[Int]] = []
        CTLineEnumerateCaretOffsets(line) { offset, index, isLeading, _ in
            offsets.append(offset)
            calls.append([index, isLeading ? 1 : 0])
        }
        r.record(key + ".carets", calls)
        if !offsets.isEmpty { numbers(key + ".caretOffsets", offsets) }
        let ink = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        if ink.isNull {
            r.record(key + ".ink", "null")
        } else {
            numbers(key + ".ink", [Double(ink.origin.x), Double(ink.origin.y), Double(ink.size.width), Double(ink.size.height)])
        }
    }
    func outcome(_ result: CTLine?, _ source: CTLine, _ key: String) {
        r.record(key + ".isNil", result == nil)
        guard let line = result else { return }
        r.record(key + ".sameObject", line === source)
        r.record(key + ".equal", line == source)
        describe(line, key)
    }
    func asked(_ key: String, _ width: Double) {
        if width.isFinite {
            r.record(key + ".asked", width, as: .geometry)
        } else {
            r.record(key + ".asked", "\(width)")
        }
    }
    @discardableResult
    func cut(_ key: String, _ line: CTLine, _ width: Double, _ type: CTLineTruncationType, _ token: CTLine?) -> CTLine? {
        asked(key, width)
        let result = CTLineCreateTruncatedLine(line, width, type, token)
        outcome(result, line, key)
        return result
    }
    @discardableResult
    func justify(_ key: String, _ line: CTLine, _ factor: CGFloat, _ width: Double) -> CTLine? {
        asked(key, width)
        let result = CTLineCreateJustifiedLine(line, factor, width)
        outcome(result, line, key)
        return result
    }
    func around(_ key: String, _ line: CTLine, _ sum: Double, _ type: CTLineTruncationType, _ token: CTLine?) {
        cut(key + ".below", line, sum - 0.01, type, token)
        cut(key + ".at", line, sum, type, token)
        cut(key + ".above", line, sum + 0.01, type, token)
    }
    let types: [(String, CTLineTruncationType)] = [("start", .start), ("end", .end), ("middle", .middle)]
    guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let token = makeLine("\u{2026}", biz20)

    for (name, text) in [("leading", "  ab cd"), ("trailing", "ab cd  "), ("ideographic", "ab\u{3000}cd ef"), ("noBreak", "ab\u{A0}cd ef"), ("lineFeed", "ab cd\n"), ("double", "ab  cd ef")] {
        let line = makeLine(text, biz20)
        describe(line, name + ".source")
        justify(name, line, 1, measured(line) + 60)
    }
    do {
        for (name, text) in [("two", "ab  cd ef"), ("three", "ab   cd ef")] {
            let line = makeLine(text, biz20)
            describe(line, name + ".run.source")
            for change in [-20, -3, 3, 8, 60] {
                justify("\(name).run\(change)", line, 1, measured(line) + Double(change))
            }
        }
        for (name, text) in [("tab", "ab\tcd ef"), ("trailingIdeographic", "ab cd\u{3000}"), ("trailingNoBreak", "ab cd\u{A0}"), ("spacesLineFeed", "ab cd  \n")] {
            let line = makeLine(text, biz20)
            describe(line, name + ".source")
            justify(name, line, 1, measured(line) + 60)
        }
    }
    do {
        let exact = "abcdefghijklmn\tx"
        let past = String(repeating: "a", count: 34) + "\tx"
        for (name, text) in [("exactStop", exact), ("twoTabs", "a\t\tb"), ("pastStops", past), ("trailingTab", "ab\t")] {
            let line = makeLine(text, biz20)
            describe(line, "made." + name)
        }
    }
    do {
        let endings: [(String, String)] = [("ideographicSpace", "a b\u{3000} "), ("spaceIdeographic", "a b \u{3000}"), ("noBreakSpace", "a b\u{A0} "), ("spaceNoBreak", "a b \u{A0}"), ("twoIdeographic", "a b\u{3000}\u{3000}"), ("twoNoBreak", "a b\u{A0}\u{A0}"), ("ideographicNoBreak", "a b\u{3000}\u{A0}"), ("noBreakIdeographic", "a b\u{A0}\u{3000}"), ("bothSides", "\u{3000} cd ef\u{3000} ")]
        for (name, text) in endings {
            let line = makeLine(text, biz20)
            describe(line, "ending.\(name).source")
            for change in [-20, -3, 3, 60] {
                justify("ending.\(name)\(change)", line, 1, measured(line) + Double(change))
            }
        }
    }
}
