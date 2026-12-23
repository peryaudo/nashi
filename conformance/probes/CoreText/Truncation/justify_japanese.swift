// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_justify_japanese(_ r: Recorder) {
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
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let token = makeLine("\u{2026}", biz20)

        let line = makeLine("\u{65E5}\u{672C}\u{8A9E}\u{306E}\u{6587}\u{7AE0}", biz20)
        describe(line, "source")
        justify("little", line, 1, measured(line) + 3)
        justify("much", line, 1, measured(line) + 100)
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let token = makeLine("\u{2026}", biz20)

        let line = makeLine("abc\u{65E5}\u{672C} de\u{3067}fg", biz20)
        describe(line, "mixed.source")
        justify("mixed.little", line, 1, measured(line) + 8)
        justify("mixed.much", line, 1, measured(line) + 120)
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let line = makeLine("\u{65E5}\u{672C}\u{8A9E}\u{306E}\u{6587}\u{7AE0}", biz20)
        for less in [1, 3] {
            justify("squeeze\(less)", line, 1, measured(line) - Double(less))
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        for (name, text) in [("kanji", "\u{65E5}\u{672C} \u{8A9E}\u{6587} \u{7AE0}\u{66F8}"), ("kana", "\u{3042}\u{3044} \u{3046}\u{3048} \u{304A}\u{304B}"), ("punctuated", "\u{65E5}\u{3002} \u{300C}\u{672C}\u{300D}\u{3001} a\u{8A9E}")] {
            let line = makeLine(text, biz20)
            describe(line, name + ".spaced.source")
            for less in [1, 3, 8, 20] {
                justify("\(name).spaced\(less)", line, 1, measured(line) - Double(less))
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("latinFirst", "a\u{8A9E} \u{65E5}\u{672C}"), ("afterStop", "\u{65E5}\u{3002} a\u{8A9E}"), ("ideographFirst", "\u{8A9E}a \u{65E5}\u{672C}"), ("both", "\u{65E5}a \u{672C}b")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".mixedGap.source")
            for less in [1, 3, 4, 5, 6, 8, 20] {
                justify("\(name).mixedGap\(less)", line, 1, measured(line) - Double(less))
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("afterLetter", "xa\u{8A9E} \u{65E5}\u{672C}"), ("afterSpace", "x ya\u{8A9E}"), ("twice", "xa\u{8A9E} \u{65E5}a\u{672C}"), ("longWord", "\u{65E5}\u{672C} xyza\u{8A9E} \u{7AE0}"), ("letterBehind", "x\u{8A9E}ab \u{65E5}\u{672C}"), ("insideWord", "xa\u{8A9E}by \u{65E5}")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".midLine.source")
            for less in [1, 3, 4, 5, 6, 8, 20, 40] {
                justify("\(name).midLine\(less)", line, 1, measured(line) - Double(less))
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("loneLetter", "\u{65E5}\u{672C} a"), ("letterBetween", "\u{65E5} a \u{672C}\u{8A9E}"), ("twoLetters", "\u{65E5}\u{672C} a \u{7AE0} b"), ("twoSpaces", "\u{65E5}\u{672C}  a"), ("letterFirst", "a \u{65E5}\u{672C} b")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".spaceBeforeLetter.source")
            for less in [0.5, 1, 2, 4, 8, 20, 40] {
                justify("\(name).spaceBeforeLetter\(Int(less * 10))", line, 1, measured(line) - less)
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("doubledThenLatin", "\u{65E5}\u{672C}  abc"), ("latinThenDoubled", "abc  \u{65E5} de"), ("doubledNoShrink", "\u{65E5}  \u{672C} \u{8A9E}"), ("tripledThenLatin", "\u{65E5}   abc de"), ("doubledLoneLetter", "\u{65E5}  a \u{672C} bcd"), ("doubledMixed", "xa\u{8A9E}  \u{65E5}a  bc"), ("doubledLeading", "  \u{65E5} abc")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".doubled.source")
            for less in [0.5, 1, 2, 4, 8, 20, 40] {
                justify("\(name).doubled\(Int(less * 10))", line, 1, measured(line) - less)
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("weather", "\u{6771}\u{4EAC}\u{306F} \u{96E8}\u{3067}\u{3059}"), ("kanaKanji", "\u{304B}\u{306A} \u{6F22}\u{304B}\u{306A}"), ("kanaRun", "\u{3072}\u{3089}\u{304C}\u{306A} \u{6F22}\u{5B57}"), ("katakana", "\u{30AB}\u{30BF}\u{30AB}\u{30CA}\u{8A9E} \u{30E9}\u{30FC}\u{30E1}\u{30F3}"), ("punctuated", "\u{96E8}\u{3067}\u{3001}\u{304B}\u{306A} \u{6F22}\u{3002}\u{3042}\u{3063}"), ("latinToo", "ab\u{304B}\u{306A} \u{6F22}\u{30AB}cd"), ("unspaced", "\u{6771}\u{4EAC}\u{306F}\u{96E8}\u{3067}\u{3059}")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".kana.source")
            for less in [0.5, 1, 2, 4, 8, 20, 40] {
                justify("\(name).kana\(Int(less * 10))", line, 1, measured(line) - less)
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("latinKana", "iPhone\u{3092}\u{4F7F}\u{3046}"), ("kanjiLatin", "\u{65E5}\u{672C}ab\u{8A9E}"), ("kanaLatinKana", "\u{3053}\u{308C}\u{306F}Swift\u{3067}\u{3059}"), ("loneLetters", "a\u{65E5}b\u{3042}c\u{672C}"), ("kanaLatin", "\u{304B}\u{306A}abc"), ("latinKanji", "abc\u{6F22}\u{5B57}"), ("stops", "ab\u{3002}\u{304B}\u{306A}\u{3001}cd\u{300C}\u{6F22}\u{300D}e")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".unspacedMixed.source")
            for less in [0.5, 1, 2, 4, 8, 20, 40] {
                justify("\(name).unspacedMixed\(Int(less * 10))", line, 1, measured(line) - less)
            }
        }
    }
    do {
        guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
        let texts: [(String, String)] = [("longEnd", "\u{30B3}\u{30D4}\u{30FC}\u{6A5F}"), ("longSpaced", "\u{30B3}\u{30FC}\u{30D2}\u{30FC} \u{3092}"), ("longLatin", "\u{30D0}\u{30FC}abc\u{30FC}\u{3042} \u{6F22}"), ("iteration", "\u{4EBA}\u{3005}\u{306E} \u{58F0}"), ("kanaIteration", "\u{3044}\u{3059}\u{309E}\u{30DF}\u{30B9}\u{30BA}\u{30FD} \u{6F22}"), ("smallKana", "\u{3063}\u{3083}\u{30C3}\u{30E3}\u{6F22} \u{3042}\u{3041}"), ("symbols", "\u{6771}\u{30FB}\u{897F}\u{301C}\u{5357}\u{FF01}\u{5317}\u{FF1F} \u{2026}\u{6F22}"), ("fullwidth", "\u{FF21}\u{FF22}\u{6F22}\u{FF11}\u{FF12} \u{FF08}\u{5B57}\u{FF09}")]
        for (name, text) in texts {
            let line = makeLine(text, biz20)
            describe(line, name + ".marks.source")
            for less in [0.5, 1, 2, 4, 8, 20, 40] {
                justify("\(name).marks\(Int(less * 10))", line, 1, measured(line) - less)
            }
        }
    }
}
