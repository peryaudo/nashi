// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_bounds_language_extents(_ r: Recorder) {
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
    for file in ["BIZUDGothic-Regular", "LiberationSans-Regular", "BIZUDGothic-Bold", "LiberationSans-Bold"] {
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
    guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let latin = makeLine("Hello", biz20)
    describe(latin, "latin")
    bounds(latin, "latin.none", [])
    bounds(latin, "latin.extents", .includeLanguageExtents)
    let japanese = makeLine("日本語。", biz20)
    describe(japanese, "japanese")
    bounds(japanese, "japanese.none", [])
    bounds(japanese, "japanese.extents", .includeLanguageExtents)
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let sans = makeLine("Typography", lib16)
    describe(sans, "sans")
    bounds(sans, "sans.none", [])
    bounds(sans, "sans.extents", .includeLanguageExtents)
    guard let bizFont10 = checkedFont("BIZUDGothic-Regular", 10) else { return }
    let bizLine10 = makeLine("Hello", bizFont10)
    describe(bizLine10, "bizLine10")
    bounds(bizLine10, "bizLine10.none", [])
    bounds(bizLine10, "bizLine10.extents", .includeLanguageExtents)
    guard let bizFont40 = checkedFont("BIZUDGothic-Regular", 40) else { return }
    let bizLine40 = makeLine("Hello", bizFont40)
    describe(bizLine40, "bizLine40")
    bounds(bizLine40, "bizLine40.none", [])
    bounds(bizLine40, "bizLine40.extents", .includeLanguageExtents)
    guard let libFont10 = checkedFont("LiberationSans", 10) else { return }
    let libLine10 = makeLine("Typography", libFont10)
    describe(libLine10, "libLine10")
    bounds(libLine10, "libLine10.none", [])
    bounds(libLine10, "libLine10.extents", .includeLanguageExtents)
    guard let libFont40 = checkedFont("LiberationSans", 40) else { return }
    let libLine40 = makeLine("Typography", libFont40)
    describe(libLine40, "libLine40")
    bounds(libLine40, "libLine40.none", [])
    bounds(libLine40, "libLine40.extents", .includeLanguageExtents)
    guard let bizBoldFont10 = checkedFont("BIZUDGothic-Bold", 10) else { return }
    let bizBoldLine10 = makeLine("日本\u{8A9E}\u{3002}", bizBoldFont10)
    describe(bizBoldLine10, "bizBoldLine10")
    bounds(bizBoldLine10, "bizBoldLine10.none", [])
    bounds(bizBoldLine10, "bizBoldLine10.extents", .includeLanguageExtents)
    guard let bizBoldFont40 = checkedFont("BIZUDGothic-Bold", 40) else { return }
    let bizBoldLine40 = makeLine("日本\u{8A9E}\u{3002}", bizBoldFont40)
    describe(bizBoldLine40, "bizBoldLine40")
    bounds(bizBoldLine40, "bizBoldLine40.none", [])
    bounds(bizBoldLine40, "bizBoldLine40.extents", .includeLanguageExtents)
    guard let libBoldFont10 = checkedFont("LiberationSans-Bold", 10) else { return }
    let libBoldLine10 = makeLine("Typography", libBoldFont10)
    describe(libBoldLine10, "libBoldLine10")
    bounds(libBoldLine10, "libBoldLine10.none", [])
    bounds(libBoldLine10, "libBoldLine10.extents", .includeLanguageExtents)
    guard let libBoldFont40 = checkedFont("LiberationSans-Bold", 40) else { return }
    let libBoldLine40 = makeLine("Typography", libBoldFont40)
    describe(libBoldLine40, "libBoldLine40")
    bounds(libBoldLine40, "libBoldLine40.none", [])
    bounds(libBoldLine40, "libBoldLine40.extents", .includeLanguageExtents)
}
