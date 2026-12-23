// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_offset_kerned_pair(_ r: Recorder) {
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
    for file in ["LiberationSans-Regular"] {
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
    func offsets(_ line: CTLine, _ key: String, _ indexes: [Int]) {
        for index in indexes {
            var secondary: CGFloat = -12345
            let primary = CTLineGetOffsetForStringIndex(line, index, &secondary)
            r.record(key + ".at" + String(index), [Double(primary), Double(secondary)], as: .geometry)
        }
    }
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let av = makeLine("AV", lib16)
    describe(av, "av")
    offsets(av, "av", [0, 1, 2])
    let to = makeLine("To", lib16)
    describe(to, "to")
    offsets(to, "to", [0, 1, 2])
    func wrapped(_ text: String, _ font: CTFont, _ width: CGFloat) -> [CTLine] {
        let string = NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: 200), transform: nil)
        let frame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(string), CFRangeMake(0, 0), path, nil)
        let lines = CTFrameGetLines(frame) as? [CTLine] ?? []
        r.record("wrapped." + text + String(Int(width)) + ".lines", lines.count)
        return lines
    }
    for (number, line) in wrapped("AVAV", lib16, 12).prefix(2).enumerated() {
        let key = "narrow" + String(number)
        describe(line, key)
        let range = CTLineGetStringRange(line)
        offsets(line, key, Array(range.location...(range.location + range.length)))
    }
    for (number, line) in wrapped("AVAV", lib16, 22).prefix(2).enumerated() {
        let key = "pairs" + String(number)
        describe(line, key)
        let range = CTLineGetStringRange(line)
        offsets(line, key, Array(range.location...(range.location + range.length)))
    }
    for (number, line) in wrapped("ToTo", lib16, 12).prefix(2).enumerated() {
        let key = "other" + String(number)
        describe(line, key)
        let range = CTLineGetStringRange(line)
        offsets(line, key, Array(range.location...(range.location + range.length)))
    }
}
