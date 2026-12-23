// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_trailing_space_kinds(_ r: Recorder) {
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

    for (name, text) in [("ideographic", "abcd\u{3000}"), ("noBreak", "abcd\u{A0}"), ("lineFeed", "abcd\n"), ("crlf", "abcd\r\n")] {
        let line = makeLine(text, biz20)
        describe(line, name + ".source")
        let width = measured(line)
        let bare = width - CTLineGetTrailingWhitespaceWidth(line)
        cut(name + ".bare", line, bare, .end, token)
        cut(name + ".belowFull", line, width - 0.01, .end, token)
    }
    do {
        let line = makeLine("ab\tcdefgh", biz20)
        describe(line, "tab.source")
        for width in [40.0, 60, 80] {
            for (name, type) in [("start", CTLineTruncationType.start), ("end", CTLineTruncationType.end), ("middle", CTLineTruncationType.middle)] {
                cut("tab.\(name)\(Int(width))", line, width, type, token)
                cut("tab.noToken.\(name)\(Int(width))", line, width, type, nil)
            }
        }
    }
    do {
        let kinds: [(String, CTLineTruncationType)] = [("start", .start), ("end", .end), ("middle", .middle)]

        for (name, text) in [("oneSpace", "Hello "), ("threeSpaces", "Hello   "), ("ideographicEnd", "Hello\u{3000}"), ("noBreakEnd", "Hello\u{A0}"), ("tabEnd", "Hello\t")] {
            let line = makeLine(text, biz20)
            describe(line, "noRoom.\(name).source")
            for (typeName, type) in kinds {
                for width in [20.01, 22, 25, 29.99] {
                    cut("noRoom.\(name).\(typeName)\(Int(width * 100))", line, width, type, token)
                }
                for width in [2.0, 5, 9.99] {
                    cut("noRoom.\(name).noToken.\(typeName)\(Int(width * 100))", line, width, type, nil)
                }
            }
        }
        for (name, text) in [("second", "a\tbcdefg"), ("first", "\tabcdef"), ("late", "abcdef\tg")] {
            let line = makeLine(text, biz20)
            describe(line, "keptTab.\(name).source")
            for width in [30.0, 50, 70] {
                for (typeName, type) in kinds {
                    cut("keptTab.\(name).\(typeName)\(Int(width))", line, width, type, token)
                    cut("keptTab.\(name).noToken.\(typeName)\(Int(width))", line, width, type, nil)
                }
            }
        }
        for (name, blank) in [("space", " "), ("ideographic", "\u{3000}"), ("noBreak", "\u{A0}"), ("lineFeed", "\n"), ("run", "  \u{3000}")] {
            let line = makeLine("abc" + blank + "defghij" + blank + "klm", biz20)
            describe(line, "middleBlank.\(name).source")
            for width in [60.0, 80, 90, 100] {
                cut("middleBlank.\(name).\(Int(width))", line, width, .middle, nil)
            }
        }
    }
}
