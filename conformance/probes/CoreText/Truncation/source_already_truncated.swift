// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_source_already_truncated(_ r: Recorder) {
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

    let line = makeLine("abcdefghij", biz20)
    guard let once = cut("once", line, 75, .end, token) else { return }
    cut("twice.start", once, 45, .start, token)
    cut("twice.end", once, 45, .end, token)
    cut("asToken", makeLine("klmnopqrst", biz20), 140, .end, once)
    do {
        let line = makeLine("abcdefghij", biz20)
        let spaced = makeLine("Hello   ", biz20)
        var sources: [(String, CTLine)] = []
        for (name, type) in types {
            if let made = cut("noToken." + name, line, 70, type, nil) { sources.append(("noToken." + name, made)) }
        }
        if let trimmed = cut("trimmed", spaced, 50, .end, token) { sources.append(("trimmed", trimmed)) }
        for (name, source) in sources {
            for (typeName, type) in types {
                cut("\(name).again.\(typeName)", source, 45, type, token)
            }
            justify(name + ".spread", source, 1, measured(source) + 30)
        }
    }
    do {
        let spaced = makeLine("abcdefgh  ", biz20)
        if let trimmed = cut("twoSpaces", spaced, 80, .end, token) {
            for width in [45.0, 60, 70] {
                for (name, type) in types {
                    cut("twoSpaces.\(name)\(Int(width))", trimmed, width, type, token)
                }
            }
        }
        let line = makeLine("abcdefghij", biz20)
        for first in [20.0, 70, 80, 90] {
            guard let ending = cut("ending\(Int(first))", line, first, .start, nil) else { continue }
            for width in [10.0, 30, 50] {
                cut("ending\(Int(first)).end\(Int(width))", ending, width, .end, nil)
                cut("ending\(Int(first)).middle\(Int(width))", ending, width, .middle, nil)
            }
        }
        let kana = makeLine("\u{3042}\u{3044}\u{3046}\u{3048}\u{304A}", biz20)
        let longer = makeLine("\u{3042}\u{3044}\u{3046}\u{3048}\u{304A}\u{304B}", biz20)
        let wide = makeLine("abcdefgh   ", biz20)
        var sources: [(String, CTLine)] = []
        if let made = cut("shared", wide, 79.99, .middle, token) { sources.append(("shared", made)) }
        if let made = cut("sharedNoToken", wide, 79.99, .middle, nil) { sources.append(("sharedNoToken", made)) }
        for (name, type) in types {
            if let made = cut("dots3.\(name)", kana, 95, type, makeLine("...", biz20)) { sources.append(("dots3.\(name)", made)) }
            if let made = cut("dots5.\(name)", longer, 111, type, makeLine(".....", biz20)) { sources.append(("dots5.\(name)", made)) }
        }
        for (name, source) in sources {
            for (typeName, type) in types {
                cut("\(name).again.\(typeName)", source, 55, type, token)
            }
            justify(name + ".spread", source, 1, measured(source) + 30)
        }
    }
    do {
        let six = makeLine("\u{3042}\u{3044}\u{3046}\u{3048}\u{304A}\u{304B}", biz20)
        if let made = cut("dots7", six, 111, .end, makeLine(".......", biz20)) {
            for (name, type) in types {
                cut("dots7.again.\(name)", made, 55, type, token)
                cut("dots7.againNoToken.\(name)", made, 55, type, nil)
            }
        }
    }
    do {
        let ten = makeLine("\u{3042}\u{3044}\u{3046}\u{3048}\u{304A}\u{304B}\u{304D}\u{304F}\u{3051}\u{3053}", biz20)
        for dots in [12, 13, 15] {
            let many = makeLine(String(repeating: ".", count: dots), biz20)
            guard let made = cut("manyDots\(dots)", ten, 171, .end, many) else { continue }
            for (name, type) in types {
                cut("manyDots\(dots).again.\(name)", made, 55, type, token)
                cut("manyDots\(dots).againNoToken.\(name)", made, 55, type, nil)
            }
        }
    }
}
