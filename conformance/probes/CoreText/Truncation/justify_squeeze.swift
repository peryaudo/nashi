// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_justify_squeeze(_ r: Recorder) {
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
    for file in ["LiberationSans-Regular"] {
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
    do {
        guard let lib16 = checkedFont("LiberationSans", 16) else { return }
        let line = makeLine("one two three", lib16)
        let width = measured(line)
        for (name, share) in [("nineTenths", 0.9), ("half", 0.5), ("tenth", 0.1)] {
            justify(name, line, 1, width * share)
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let token = makeLine("\u{2026}", biz20)

        let line = makeLine("ab cd ef gh", biz20)
        let factors: [(String, CGFloat)] = [("zero", 0), ("half", 0.5), ("full", 1)]
        for (name, factor) in factors {
            justify("factor." + name, line, factor, measured(line) - 20)
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20), let biz40 = checkedFont("BIZUDGothic-Regular", 40) else { return }
        let line = makeLine("ab cd ef gh", biz20)
        let factors: [(String, CGFloat)] = [("quarter", 0.25), ("almost", 0.99)]
        for (name, factor) in factors {
            justify("factor." + name, line, factor, measured(line) - 20)
        }
        let large = makeLine("ab cd ef", biz40)
        describe(large, "large.source")
        for change in [-60, -20, -5, 20, 50, 80, 200] {
            justify("large\(change)", large, 1, measured(large) + Double(change))
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        func squeeze(_ key: String, _ text: String, _ amounts: [Double]) {
            let line = makeLine(text, biz20)
            describe(line, key + ".source")
            for less in amounts {
                justify("\(key).less\(Int(less))", line, 1, measured(line) - less)
            }
        }
        let texts: [(String, String)] = [("sentence", "Item 12, total: 345!"), ("list", "a,b;c-d"), ("mixed", "\u{65E5}12\u{672C} (3)"), ("digits", "0123456789"), ("digitsSpaced", "a 01 b23 45c 6 \u{65E5}7 \u{3042}89"), ("digitsUnspaced", "ab01\u{65E5}23\u{3042}45cd")]
        for (name, text) in texts {
            squeeze("ascii.\(name)", text, [1, 4, 8, 20, 40])
        }
        for value in (0x21...0x7E) {
            guard let scalar = Unicode.Scalar(value) else { continue }
            let character = Character(scalar)
            if character.isLetter || character.isNumber || character == "." { continue }
            let m = String(character)
            let key = "ascii.mark" + String(value, radix: 16)
            squeeze(key + ".unspaced", "ab" + m + m + "1" + m + "\u{65E5}" + m + "\u{3042}", [1, 4, 20])
            squeeze(key + ".spaced", "x" + m + " " + m + "y 1" + m + " " + m + "2 \u{65E5}" + m + " \u{3042}", [1, 4, 20])
        }
    }
}
