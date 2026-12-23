// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_source_justified(_ r: Recorder) {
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
    for file in ["BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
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

    let line = makeLine("ab cd ef", biz20)
    guard let spread = justify("justified", line, 1, 120) else { return }
    cut("end", spread, 75, .end, token)
    cut("start", spread, 75, .start, token)
    guard let wideToken = justify("token", makeLine(". .", biz20), 1, 50) else { return }
    cut("justifiedToken", line, 75, .end, wideToken)
    do {
        guard let bold20 = checkedFont("BIZUDGothic-Bold", 20) else { return }
        let line = makeLine("ab cd ef gh", biz20)
        guard let mixed = cut("twoFonts", line, 75, .end, makeLine("\u{2026}", bold20)) else { return }
        justify("twoFonts.wide", mixed, 1, measured(mixed) + 40)
        justify("twoFonts.narrow", mixed, 1, measured(mixed) - 3)
    }
    do {
        guard let biz32 = checkedFont("BIZUDGothic-Regular", 32) else { return }
        let line = makeLine("ab cd ef gh", biz20)
        let large = makeLine("\u{2026}", biz32)
        for (name, type) in types {
            guard let mixed = cut("twoSizes.\(name)", line, 105, type, large) else { continue }
            for change in [-20, -3, 3, 40, 150] {
                justify("twoSizes.\(name)\(change)", mixed, 1, measured(mixed) + Double(change))
            }
        }
    }
    do {
        guard let biz32 = checkedFont("BIZUDGothic-Regular", 32) else { return }
        let line = makeLine("ab cd ef gh", biz20)
        for (tokenName, text) in [("behind", "\u{2026} "), ("before", " \u{2026}"), ("both", " \u{2026} ")] {
            let large = makeLine(text, biz32)
            for (name, type) in types {
                let key = "largeSpace.\(tokenName).\(name)"
                guard let mixed = cut(key, line, 115, type, large) else { continue }
                for change in [-20, -6, -3, 3, 20, 60, 150] {
                    justify("\(key)\(change)", mixed, 1, measured(mixed) + Double(change))
                }
            }
        }
    }
}
