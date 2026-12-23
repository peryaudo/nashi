// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_trailing_spaces_compare(_ r: Recorder) {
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

    let line = makeLine("Hello   ", biz20)
    describe(line, "source")
    let width = measured(line)
    let bare = width - CTLineGetTrailingWhitespaceWidth(line)
    for (name, w) in [("full", width), ("belowFull", width - 0.01), ("between", (width + bare) / 2), ("bare", bare), ("belowBare", bare - 0.01)] {
        cut("end." + name, line, w, .end, token)
    }
    cut("start.between", line, (width + bare) / 2, .start, token)
    cut("middle.between", line, (width + bare) / 2, .middle, token)
    do {
        let line = makeLine("abcdefgh   ", biz20)
        describe(line, "visibleWide.source")
        for (name, type) in [("start", CTLineTruncationType.start), ("middle", CTLineTruncationType.middle)] {
            for width in [55.0, 79.99] {
                cut("visibleWide.\(name)\(Int(width))", line, width, type, token)
                cut("visibleWide.noToken.\(name)\(Int(width))", line, width, type, nil)
            }
        }
    }
    do {
        func offsets(_ result: CTLine?, _ key: String, _ count: Int) {
            guard let line = result else { return }
            var primary: [Double] = []
            var secondary: [Double] = []
            for index in 0...count {
                var second: CGFloat = 0
                primary.append(Double(CTLineGetOffsetForStringIndex(line, index, &second)))
                secondary.append(Double(second))
            }
            numbers(key + ".offsets", primary)
            numbers(key + ".secondary", secondary)
        }
        let long = makeLine("abcdefgh   ", biz20)
        for width in [55.0, 79.99] {
            offsets(CTLineCreateTruncatedLine(long, width, .middle, token), "shared.token\(Int(width))", 11)
            offsets(CTLineCreateTruncatedLine(long, width, .middle, nil), "shared.noToken\(Int(width))", 11)
        }
        let hello = makeLine("Hello   ", biz20)
        let two = makeLine("abcdefgh  ", biz20)
        for (name, type) in types {
            offsets(CTLineCreateTruncatedLine(hello, 50, type, token), "lost.hello.\(name)", 8)
            offsets(CTLineCreateTruncatedLine(two, 80, type, token), "lost.two.\(name)", 10)
        }
    }
}
