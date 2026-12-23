// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_bounds_hanging_punctuation_latin(_ r: Recorder) {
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
    guard let biz20 = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let period = makeLine(".ab.", biz20)
    describe(period, "period")
    bounds(period, "period.none", [])
    bounds(period, "period.hanging", .useHangingPunctuation)
    let comma = makeLine(",ab,", biz20)
    describe(comma, "comma")
    bounds(comma, "comma.none", [])
    bounds(comma, "comma.hanging", .useHangingPunctuation)
    let hyphen = makeLine("-ab-", biz20)
    describe(hyphen, "hyphen")
    bounds(hyphen, "hyphen.none", [])
    bounds(hyphen, "hyphen.hanging", .useHangingPunctuation)
    let quote = makeLine("\"ab\"", biz20)
    describe(quote, "quote")
    bounds(quote, "quote.none", [])
    bounds(quote, "quote.hanging", .useHangingPunctuation)
    let curly = makeLine("\u{201C}ab\u{201D}", biz20)
    describe(curly, "curly")
    bounds(curly, "curly.none", [])
    bounds(curly, "curly.hanging", .useHangingPunctuation)
    let dash = makeLine("\u{2014}ab\u{2014}", biz20)
    describe(dash, "dash")
    bounds(dash, "dash.none", [])
    bounds(dash, "dash.hanging", .useHangingPunctuation)
    let star = makeLine("*ab*", biz20)
    describe(star, "star")
    bounds(star, "star.none", [])
    bounds(star, "star.hanging", .useHangingPunctuation)
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let sans = makeLine("\"ab.", lib16)
    describe(sans, "sans")
    bounds(sans, "sans.none", [])
    bounds(sans, "sans.hanging", .useHangingPunctuation)
}
