// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_bounds_hanging_punctuation_japanese(_ r: Recorder) {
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
    let comma = makeLine("、日本、", biz20)
    describe(comma, "comma")
    bounds(comma, "comma.none", [])
    bounds(comma, "comma.hanging", .useHangingPunctuation)
    let stop = makeLine("。日本。", biz20)
    describe(stop, "stop")
    bounds(stop, "stop.none", [])
    bounds(stop, "stop.hanging", .useHangingPunctuation)
    let corner = makeLine("「日本」", biz20)
    describe(corner, "corner")
    bounds(corner, "corner.none", [])
    bounds(corner, "corner.hanging", .useHangingPunctuation)
    let paren = makeLine("\u{FF08}日本\u{FF09}", biz20)
    describe(paren, "paren")
    bounds(paren, "paren.none", [])
    bounds(paren, "paren.hanging", .useHangingPunctuation)
    let cornerTurned = makeLine("\u{300D}日本\u{300C}", biz20)
    describe(cornerTurned, "cornerTurned")
    bounds(cornerTurned, "cornerTurned.none", [])
    bounds(cornerTurned, "cornerTurned.hanging", .useHangingPunctuation)
    let white = makeLine("\u{300E}日本\u{300F}", biz20)
    describe(white, "white")
    bounds(white, "white.none", [])
    bounds(white, "white.hanging", .useHangingPunctuation)
    let whiteTurned = makeLine("\u{300F}日本\u{300E}", biz20)
    describe(whiteTurned, "whiteTurned")
    bounds(whiteTurned, "whiteTurned.none", [])
    bounds(whiteTurned, "whiteTurned.hanging", .useHangingPunctuation)
    let prime = makeLine("\u{301D}日本\u{301F}", biz20)
    describe(prime, "prime")
    bounds(prime, "prime.none", [])
    bounds(prime, "prime.hanging", .useHangingPunctuation)
    let primeTurned = makeLine("\u{301F}日本\u{301D}", biz20)
    describe(primeTurned, "primeTurned")
    bounds(primeTurned, "primeTurned.none", [])
    bounds(primeTurned, "primeTurned.hanging", .useHangingPunctuation)
    let wideStop = makeLine("\u{FF0E}日本\u{FF0E}", biz20)
    describe(wideStop, "wideStop")
    bounds(wideStop, "wideStop.none", [])
    bounds(wideStop, "wideStop.hanging", .useHangingPunctuation)
    let wideComma = makeLine("\u{FF0C}日本\u{FF0C}", biz20)
    describe(wideComma, "wideComma")
    bounds(wideComma, "wideComma.none", [])
    bounds(wideComma, "wideComma.hanging", .useHangingPunctuation)
    let halfStop = makeLine("\u{FF61}日本\u{FF61}", biz20)
    describe(halfStop, "halfStop")
    bounds(halfStop, "halfStop.none", [])
    bounds(halfStop, "halfStop.hanging", .useHangingPunctuation)
    let halfComma = makeLine("\u{FF64}日本\u{FF64}", biz20)
    describe(halfComma, "halfComma")
    bounds(halfComma, "halfComma.none", [])
    bounds(halfComma, "halfComma.hanging", .useHangingPunctuation)
    let wideQuote = makeLine("\u{FF02}日本\u{FF02}", biz20)
    describe(wideQuote, "wideQuote")
    bounds(wideQuote, "wideQuote.none", [])
    bounds(wideQuote, "wideQuote.hanging", .useHangingPunctuation)
    let wideApostrophe = makeLine("\u{FF07}日本\u{FF07}", biz20)
    describe(wideApostrophe, "wideApostrophe")
    bounds(wideApostrophe, "wideApostrophe.none", [])
    bounds(wideApostrophe, "wideApostrophe.hanging", .useHangingPunctuation)
    let wideHyphen = makeLine("\u{FF0D}日本\u{FF0D}", biz20)
    describe(wideHyphen, "wideHyphen")
    bounds(wideHyphen, "wideHyphen.none", [])
    bounds(wideHyphen, "wideHyphen.hanging", .useHangingPunctuation)
    let wideStar = makeLine("\u{FF0A}日本\u{FF0A}", biz20)
    describe(wideStar, "wideStar")
    bounds(wideStar, "wideStar.none", [])
    bounds(wideStar, "wideStar.hanging", .useHangingPunctuation)
}
