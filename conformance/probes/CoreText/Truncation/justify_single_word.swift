// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_justify_single_word(_ r: Recorder) {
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
    for file in ["LiberationSans-Regular", "BIZUDGothic-Regular"] {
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
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let line = makeLine("minimum", lib16)
    describe(line, "source")
    justify("little", line, 1, measured(line) + 3)
    justify("much", line, 1, measured(line) * 3)
    do {
        for less in [1, 3] {
            justify("squeeze\(less)", line, 1, measured(line) - Double(less))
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
        let texts: [(String, String)] = [("cafe", "caf\u{E9} au lait"), ("german", "\u{FC}ber\u{DF} \u{C5}ngstr\u{F6}m"), ("guillemets", "\u{AB}a\u{BB} 20\u{B0}")]
        for (name, text) in texts {
            squeeze("latin1.\(name)", text, [1, 4, 8, 20])
        }
        // Every letter of Latin-1 and of Latin Extended-A, eight to a line.
        var letters: [Character] = []
        for value in Array(0xC0...0xFF) + Array(0x100...0x17F) {
            if value == 0xD7 || value == 0xF7 { continue }
            guard let scalar = Unicode.Scalar(value) else { continue }
            letters.append(Character(scalar))
        }
        for start in stride(from: 0, to: letters.count, by: 8) {
            let chunk = Array(letters[start..<min(start + 8, letters.count)])
            let head = String(chunk.prefix(4))
            let tail = String(chunk.dropFirst(4))
            squeeze("latin1.letters\(start)", head + "\u{65E5}" + tail + " \u{3042} " + head, [1, 4, 8, 20])
        }
        // Every other printable character of Latin-1 but the soft hyphen.
        for value in Array(0xA1...0xBF) + [0xD7, 0xF7] {
            if value == 0xAD { continue }
            guard let scalar = Unicode.Scalar(value) else { continue }
            let m = String(Character(scalar))
            let key = "latin1.mark" + String(value, radix: 16)
            squeeze(key + ".unspaced", "ab" + m + m + "1" + m + "\u{65E5}" + m + "\u{3042}", [1, 4, 20])
            squeeze(key + ".spaced", "x" + m + " " + m + "y 1" + m + " " + m + "2 \u{65E5}" + m + " \u{3042}", [1, 4, 20])
        }
    }
}
