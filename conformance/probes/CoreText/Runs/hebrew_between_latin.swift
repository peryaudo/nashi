// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the test font files, not registered with the system (ADR-0296).
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_hebrew_between_latin(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
        var directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    var registered: [URL] = []
    for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    let regular = "LiberationSans", bold = "LiberationSans-Bold"
    let gothic = "BIZUDGothic-Regular", gothicBold = "BIZUDGothic-Bold"
    for name in [regular, bold, gothic, gothicBold] {
        let made = CTFontCreateWithName(name as CFString, 12, nil)
        if CTFontCopyPostScriptName(made) as String != name {
            r.record("testFontAvailable", false)
            return
        }
    }
    typealias A = [NSAttributedString.Key: Any]
    func font(_ name: String, _ size: CGFloat) -> CTFont { CTFontCreateWithName(name as CFString, size, nil) }
    func key(_ name: CFString) -> NSAttributedString.Key { NSAttributedString.Key(name as String) }
    let fontKey = key(kCTFontAttributeName)
    func text(_ string: String, _ face: CTFont?, _ extra: A = [:]) -> NSMutableAttributedString {
        var attributes = extra
        if let face { attributes[fontKey] = face }
        return NSMutableAttributedString(string: string, attributes: attributes)
    }
    func line(_ string: NSAttributedString) -> CTLine {
        CTLineCreateWithAttributedString(string as CFAttributedString)
    }
    func runs(_ made: CTLine) -> [CTRun] { CTLineGetGlyphRuns(made) as! [CTRun] }
    func attributes(_ run: CTRun) -> NSDictionary { CTRunGetAttributes(run) as NSDictionary }
    func keys(_ run: CTRun) -> [String] { attributes(run).allKeys.map { ($0 as? String) ?? String(describing: $0) }.sorted() }
    func face(_ run: CTRun) -> [String] {
        guard let value = attributes(run)[kCTFontAttributeName as String] else { return [] }
        let used = value as! CTFont
        return [CTFontCopyPostScriptName(used) as String, String(Double(CTFontGetSize(used)))]
    }
    func glyphs(_ run: CTRun) -> [Int] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CGGlyph](repeating: 0, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetGlyphs(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { Int($0) }
    }
    func positions(_ run: CTRun) -> [[Double]] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CGPoint](repeating: .zero, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetPositions(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { [Double($0.x), Double($0.y)] }
    }
    func advances(_ run: CTRun) -> [[Double]] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CGSize](repeating: .zero, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetAdvances(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { [Double($0.width), Double($0.height)] }
    }
    func indices(_ run: CTRun) -> [Int] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CFIndex](repeating: 0, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetStringIndices(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { Int($0) }
    }
    func stringRange(_ run: CTRun) -> [Int] {
        let range = CTRunGetStringRange(run)
        return [Int(range.location), Int(range.length)]
    }
    func status(_ run: CTRun) -> Int { Int(CTRunGetStatus(run).rawValue) }
    // Width, ascent, descent and leading of a range of glyphs; the zero range is the whole run.
    func bounds(_ run: CTRun, _ location: Int = 0, _ length: Int = 0) -> [Double] {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTRunGetTypographicBounds(run, CFRangeMake(location, length), &ascent, &descent, &leading)
        return [width, Double(ascent), Double(descent), Double(leading)]
    }
    func structure(_ name: String, _ made: CTLine) {
        let all = runs(made)
        r.record(name + ".runCount", all.count)
        r.record(name + ".lineGlyphs", CTLineGetGlyphCount(made))
        for (i, run) in all.prefix(16).enumerated() {
            let prefix = name + ".run" + String(i)
            r.record(prefix + ".count", CTRunGetGlyphCount(run))
            r.record(prefix + ".range", stringRange(run))
            r.record(prefix + ".indices", indices(run))
            r.record(prefix + ".status", status(run))
            r.record(prefix + ".keys", keys(run))
        }
    }
    func places(_ name: String, _ made: CTLine) {
        for (i, run) in runs(made).prefix(16).enumerated() {
            let prefix = name + ".run" + String(i)
            r.record(prefix + ".positions", positions(run), as: .geometry)
            r.record(prefix + ".advances", advances(run), as: .geometry)
            r.record(prefix + ".bounds", bounds(run), as: .geometry)
        }
    }
    func dump(_ name: String, _ made: CTLine) {
        structure(name, made)
        places(name, made)
        for (i, run) in runs(made).prefix(16).enumerated() {
            let prefix = name + ".run" + String(i)
            r.record(prefix + ".glyphs", glyphs(run))
            r.record(prefix + ".font", face(run))
        }
    }

    let plain = font(regular, 32)
    dump("middle", line(text("ab \u{05D0}\u{05D1}\u{05D2} cd", plain)))
    dump("digits", line(text("x \u{05D0}\u{05D1} 45 y", plain)))
    dump("latinAfter", line(text("\u{05D0}\u{05D1} ok", plain)))
    let colored = text("a\u{05D0}\u{05D1}\u{05D2}b", plain)
    colored.addAttribute(key(kCTKernAttributeName), value: 2.0, range: NSRange(location: 2, length: 1))
    dump("split", line(colored))
    // Also the line's own width and trailing whitespace.
    func whole(_ name: String, _ string: String) {
        let made = line(text(string, plain))
        dump(name, made)
        r.record(name + ".lineWidth", CTLineGetTypographicBounds(made, nil, nil, nil), as: .geometry)
        r.record(name + ".lineTrailing", CTLineGetTrailingWhitespaceWidth(made), as: .geometry)
    }
    whole("latinThenLineFeed", "ab \u{05D0}\u{05D1}\n")
    whole("latinThenSpace", "ab \u{05D2}\u{05D3} ")
    whole("rightToLeftSpace", "\u{05D3}\u{05D4} ")
    // The two directional marks beside right-to-left letters, and first and last in a word.
    for (name, string) in [("markBefore", "ab \u{200F}\u{05D0}\u{05D1}"), ("markThenDigits", "\u{05D0}\u{05D1}\u{200E} 12"),
                           ("leftMarkFirst", "\u{200E}\u{05D0}\u{05D1}"), ("leftMarkLast", "\u{05D0}\u{05D1}\u{200E}"),
                           ("rightMarkFirst", "\u{200F}\u{05D0}\u{05D1}"), ("rightMarkLast", "\u{05D0}\u{05D1}\u{200F}")] {
        dump(name, line(text(string, plain)))
    }
}
