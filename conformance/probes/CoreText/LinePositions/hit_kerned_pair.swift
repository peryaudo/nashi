// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_hit_kerned_pair(_ r: Recorder) {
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
    func hits(_ line: CTLine, _ key: String, _ xs: [Double], _ y: Double = 0) {
        r.record(key, xs.map { CTLineGetStringIndexForPosition(line, CGPoint(x: $0, y: y)) })
    }
    func steps(_ first: Double, _ last: Double, _ step: Double) -> [Double] {
        Array(stride(from: first, through: last, by: step))
    }
    guard let lib16 = checkedFont("LiberationSans", 16) else { return }
    let av = makeLine("AV", lib16)
    describe(av, "av")
    hits(av, "av.fine", steps(4, 6, 0.125))
    hits(av, "av.coarse", steps(8, 22, 0.5))
    let to = makeLine("To", lib16)
    describe(to, "to")
    hits(to, "to.hits", steps(3, 16, 0.25))
    func around(_ line: CTLine, _ key: String, _ middle: Double) {
        let first = ((middle * 8).rounded(.down) - 12) / 8
        let xs = (0...24).map { first + Double($0) / 8 }
        r.record(key + ".first", first, as: .geometry)
        hits(line, key + ".hits", xs)
    }
    for width: CGFloat in [12, 22] {
        let string = NSAttributedString(string: "AVAV", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): lib16]) as CFAttributedString
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: 200), transform: nil)
        let frame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(string), CFRangeMake(0, 0), path, nil)
        let key = "wrapped" + String(Int(width))
        guard let line = (CTFrameGetLines(frame) as? [CTLine])?.first else {
            r.record(key + ".available", false)
            continue
        }
        describe(line, key)
        var edges: [Double] = []
        CTLineEnumerateCaretOffsets(line) { offset, _, _, _ in edges.append(offset) }
        r.record(key + ".edges", edges, as: .geometry)
        guard let end = edges.last else { continue }
        around(line, key + ".half", end / 2)
        if let before = edges.last(where: { $0 < end }), before > 0 {
            around(line, key + ".lastCharacter", (before + end) / 2)
        }
    }
}
