// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_bounds_combined_options(_ r: Recorder) {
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
    func bounds(_ line: CTLine, _ key: String, _ options: CTLineBoundsOptions) {
        let rect = CTLineGetBoundsWithOptions(line, options)
        let values = [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)]
        if rect.isNull {
            r.record(key, "null")
        } else if rect.isInfinite || !values.allSatisfy({ $0.isFinite }) {
            r.record(key, "infinite")
        } else {
            r.record(key, values, as: .geometry)
        }
    }
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let word = makeLine("Typo.", lib16)
    describe(word, "word")
    bounds(word, "word.opticalPath", [.useOpticalBounds, .useGlyphPathBounds])
    bounds(word, "word.extentsPath", [.includeLanguageExtents, .useGlyphPathBounds])
    bounds(word, "word.leadingPath", [.excludeTypographicLeading, .useGlyphPathBounds])
    bounds(word, "word.leadingExtents", [.excludeTypographicLeading, .includeLanguageExtents])
    guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let japanese = makeLine("日本。", biz20)
    describe(japanese, "japanese")
    bounds(japanese, "japanese.opticalPath", [.useOpticalBounds, .useGlyphPathBounds])
    bounds(japanese, "japanese.extentsPath", [.includeLanguageExtents, .useGlyphPathBounds])
    bounds(japanese, "japanese.leadingPath", [.excludeTypographicLeading, .useGlyphPathBounds])
    bounds(japanese, "japanese.leadingExtents", [.excludeTypographicLeading, .includeLanguageExtents])
    let punctuated = makeLine("\"Typo.\"", lib16)
    describe(punctuated, "punctuated")
    bounds(punctuated, "punctuated.none", [])
    bounds(punctuated, "punctuated.hanging", .useHangingPunctuation)
    bounds(punctuated, "punctuated.path", .useGlyphPathBounds)
    bounds(punctuated, "punctuated.extents", .includeLanguageExtents)
    bounds(punctuated, "punctuated.leading", .excludeTypographicLeading)
    bounds(punctuated, "punctuated.hangingPath", [.useHangingPunctuation, .useGlyphPathBounds])
    bounds(punctuated, "punctuated.hangingExtents", [.useHangingPunctuation, .includeLanguageExtents])
    bounds(punctuated, "punctuated.hangingLeading", [.useHangingPunctuation, .excludeTypographicLeading])
    bounds(punctuated, "punctuated.opticalHanging", [.useOpticalBounds, .useHangingPunctuation])
    bounds(punctuated, "punctuated.opticalExtents", [.useOpticalBounds, .includeLanguageExtents])
    bounds(punctuated, "punctuated.opticalLeading", [.useOpticalBounds, .excludeTypographicLeading])
}
