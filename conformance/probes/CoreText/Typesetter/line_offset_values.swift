// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

// U9
func probe_CoreText_Typesetter_line_offset_values(_ r: Recorder) {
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
        let matches = CTFontCopyPostScriptName(font) as String == name
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    guard let biz = checkedFont("BIZUDGothic-Regular", 20),
          let sans = checkedFont("LiberationSans", 16) else { return }
    func attributed(_ text: String, _ font: CTFont) -> CFAttributedString {
        NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
    }
    func typesetter(_ text: String, _ font: CTFont) -> CTTypesetter {
        CTTypesetterCreateWithAttributedString(attributed(text, font))
    }
    func describe(_ line: CTLine, _ key: String) {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(line)
        let height = Double(ascent + descent + leading)
        r.record(key + ".range", [range.location, range.length])
        r.record(key + ".metrics", [Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(key + ".glyphs", CTLineGetGlyphCount(line))
        r.record(key + ".trailing", CTLineGetTrailingWhitespaceWidth(line), as: .geometry)
        if width.isFinite && width >= 0 && range.location >= 0 && range.length >= 0 {
            r.record(key + ".measure", text: TextMeasurement(lines: [
                .init(location: range.location, length: range.length, width: width, height: height)
            ], width: width, height: height))
        } else {
            r.record(key + ".oddWidth", width.isFinite ? String(width) : "nonfinite")
        }
    }
    func part(_ setter: CTTypesetter, _ location: Int, _ length: Int, _ key: String) {
        describe(CTTypesetterCreateLine(setter, CFRangeMake(location, length)), key)
    }
    let setter = typesetter("abc def", biz)
    for (number, offset) in [0.0, 5.0, 100.0, -5.0].enumerated() {
        let line = CTTypesetterCreateLineWithOffset(setter, CFRangeMake(0, 0), offset)
        let key = "case\(number)"
        describe(line, key)
        r.record(key + ".first", Double(CTLineGetOffsetForStringIndex(line, 0, nil)), as: .geometry)
        let bounds = CTLineGetBoundsWithOptions(line, [])
        r.record(key + ".bounds", [Double(bounds.minX), Double(bounds.minY), Double(bounds.width), Double(bounds.height)], as: .geometry)
    }
}
