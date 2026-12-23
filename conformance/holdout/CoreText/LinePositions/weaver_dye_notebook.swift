// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_weaver_dye_notebook(_ r: Recorder) {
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
    guard let biz26 = checkedFont("BIZUDGothic-Regular", 26) else { return }
    let first = makeLine("\u{BB}xy. ", biz26)
    describe(first, "first")
    bounds(first, "first.none", [])
    bounds(first, "first.hanging", .useHangingPunctuation)
    let second = makeLine("xy,\"\n", biz26)
    describe(second, "second")
    bounds(second, "second.none", [])
    bounds(second, "second.hanging", .useHangingPunctuation)
    let third = makeLine(",", biz26)
    describe(third, "third")
    bounds(third, "third.none", [])
    bounds(third, "third.hanging", .useHangingPunctuation)
    guard let lib30 = checkedFont("LiberationSans", 30) else { return }
    let fourth = makeLine("WAY.", lib30)
    describe(fourth, "fourth")
    bounds(fourth, "fourth.none", [])
    bounds(fourth, "fourth.hanging", .useHangingPunctuation)
    let fifth = makeLine("for,  ", lib30)
    describe(fifth, "fifth")
    bounds(fifth, "fifth.none", [])
    bounds(fifth, "fifth.hanging", .useHangingPunctuation)
}
