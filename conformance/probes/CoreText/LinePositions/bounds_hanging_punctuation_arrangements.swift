// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_bounds_hanging_punctuation_arrangements(_ r: Recorder) {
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
    let spaceAfter = makeLine("ab. ", biz20)
    describe(spaceAfter, "spaceAfter")
    bounds(spaceAfter, "spaceAfter.none", [])
    bounds(spaceAfter, "spaceAfter.hanging", .useHangingPunctuation)
    let spaceBefore = makeLine(" \"ab", biz20)
    describe(spaceBefore, "spaceBefore")
    bounds(spaceBefore, "spaceBefore.none", [])
    bounds(spaceBefore, "spaceBefore.hanging", .useHangingPunctuation)
    let feedAfter = makeLine("ab.\n", biz20)
    describe(feedAfter, "feedAfter")
    bounds(feedAfter, "feedAfter.none", [])
    bounds(feedAfter, "feedAfter.hanging", .useHangingPunctuation)
    let doubled = makeLine("ab..", biz20)
    describe(doubled, "doubled")
    bounds(doubled, "doubled.none", [])
    bounds(doubled, "doubled.hanging", .useHangingPunctuation)
    let stopQuote = makeLine("ab.\"", biz20)
    describe(stopQuote, "stopQuote")
    bounds(stopQuote, "stopQuote.none", [])
    bounds(stopQuote, "stopQuote.hanging", .useHangingPunctuation)
    let quoteQuote = makeLine("\"\"ab", biz20)
    describe(quoteQuote, "quoteQuote")
    bounds(quoteQuote, "quoteQuote.none", [])
    bounds(quoteQuote, "quoteQuote.hanging", .useHangingPunctuation)
    let loneStop = makeLine(".", biz20)
    describe(loneStop, "loneStop")
    bounds(loneStop, "loneStop.none", [])
    bounds(loneStop, "loneStop.hanging", .useHangingPunctuation)
    let loneQuote = makeLine("\"", biz20)
    describe(loneQuote, "loneQuote")
    bounds(loneQuote, "loneQuote.none", [])
    bounds(loneQuote, "loneQuote.hanging", .useHangingPunctuation)
    let bareTail = makeLine("ab ", biz20)
    describe(bareTail, "bareTail")
    bounds(bareTail, "bareTail.none", [])
    bounds(bareTail, "bareTail.hanging", .useHangingPunctuation)
    let bareHead = makeLine(" ab", biz20)
    describe(bareHead, "bareHead")
    bounds(bareHead, "bareHead.none", [])
    bounds(bareHead, "bareHead.hanging", .useHangingPunctuation)
    let bareBlank = makeLine("   ", biz20)
    describe(bareBlank, "bareBlank")
    bounds(bareBlank, "bareBlank.none", [])
    bounds(bareBlank, "bareBlank.hanging", .useHangingPunctuation)
    let wideTail = makeLine("ab\u{3000}", biz20)
    describe(wideTail, "wideTail")
    bounds(wideTail, "wideTail.none", [])
    bounds(wideTail, "wideTail.hanging", .useHangingPunctuation)
    let solidTail = makeLine("ab\u{A0}", biz20)
    describe(solidTail, "solidTail")
    bounds(solidTail, "solidTail.none", [])
    bounds(solidTail, "solidTail.hanging", .useHangingPunctuation)
    let stopWideTail = makeLine("\u{65E5}\u{672C}\u{3002}\u{3000}", biz20)
    describe(stopWideTail, "stopWideTail")
    bounds(stopWideTail, "stopWideTail.none", [])
    bounds(stopWideTail, "stopWideTail.hanging", .useHangingPunctuation)
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let kernStop = makeLine("AV.", lib16)
    describe(kernStop, "kernStop")
    bounds(kernStop, "kernStop.none", [])
    bounds(kernStop, "kernStop.hanging", .useHangingPunctuation)
    let kernComma = makeLine("ar,", lib16)
    describe(kernComma, "kernComma")
    bounds(kernComma, "kernComma.none", [])
    bounds(kernComma, "kernComma.hanging", .useHangingPunctuation)
    let kernApostrophe = makeLine("AL\u{2019}", lib16)
    describe(kernApostrophe, "kernApostrophe")
    bounds(kernApostrophe, "kernApostrophe.none", [])
    bounds(kernApostrophe, "kernApostrophe.hanging", .useHangingPunctuation)
    let kernHyphen = makeLine("AV-", lib16)
    describe(kernHyphen, "kernHyphen")
    bounds(kernHyphen, "kernHyphen.none", [])
    bounds(kernHyphen, "kernHyphen.hanging", .useHangingPunctuation)
    let kernQuotes = makeLine("\u{2018}\u{2018}ab\u{2019}\u{2019}", lib16)
    describe(kernQuotes, "kernQuotes")
    bounds(kernQuotes, "kernQuotes.none", [])
    bounds(kernQuotes, "kernQuotes.hanging", .useHangingPunctuation)
    let splitTail = makeLine("ab. .", biz20)
    describe(splitTail, "splitTail")
    bounds(splitTail, "splitTail.none", [])
    bounds(splitTail, "splitTail.hanging", .useHangingPunctuation)
    let splitHead = makeLine(". \"ab", biz20)
    describe(splitHead, "splitHead")
    bounds(splitHead, "splitHead.none", [])
    bounds(splitHead, "splitHead.hanging", .useHangingPunctuation)
    let splitQuote = makeLine("ab\" .", biz20)
    describe(splitQuote, "splitQuote")
    bounds(splitQuote, "splitQuote.none", [])
    bounds(splitQuote, "splitQuote.hanging", .useHangingPunctuation)
    for (tag, text, width) in [("closing", "A\u{2019}\u{2019}A", 15), ("opening", "A\u{2018}\u{2018}A", 15), ("spaced", "ar. ar.", 30)] {
        let string = NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): lib16]) as CFAttributedString
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: CGFloat(width), height: 200), transform: nil)
        let frame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(string), CFRangeMake(0, 0), path, nil)
        let found = CTFrameGetLines(frame) as? [CTLine] ?? []
        r.record(tag + ".lines", found.count)
        for (number, line) in found.prefix(2).enumerated() {
            let key = tag + String(number)
            describe(line, key)
            bounds(line, key + ".none", [])
            bounds(line, key + ".hanging", .useHangingPunctuation)
        }
    }
}
