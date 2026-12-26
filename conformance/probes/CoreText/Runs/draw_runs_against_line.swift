// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the test font files, not registered with the system (ADR-0296).
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_draw_runs_against_line(_ r: Recorder) {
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
    // A 256 by 256 white bitmap; sample points are in its own coordinates, y upward from the bottom.
    func canvas() -> CGContext? {
        guard let context = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            r.record("context", false)
            return nil
        }
        context.saveGState()
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        context.restoreGState()
        return context
    }
    func sample(_ name: String, _ context: CGContext, _ points: [(Double, Double)]) {
        guard let data = context.data else { r.record(name + ".data", false); return }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let stride = context.bytesPerRow
        let values: [[Double]] = points.map { point in
            let offset = (255 - Int(point.1)) * stride + Int(point.0) * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(name, values, as: .sample)
    }
    func position(_ name: String, _ context: CGContext) {
        r.record(name, [Double(context.textPosition.x), Double(context.textPosition.y)], as: .geometry)
    }
    let red = CGColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    let blue = CGColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1)
    let colorKey = key(kCTForegroundColorAttributeName)

    let string = text("II", font(regular, 128))
    string.addAttribute(colorKey, value: red, range: NSRange(location: 0, length: 1))
    string.addAttribute(colorKey, value: blue, range: NSRange(location: 1, length: 1))
    let made = line(string)
    let points: [(Double, Double)] = [(37, 70), (55, 70), (73, 70), (108, 70), (144, 70)]
    guard let whole = canvas(), let each = canvas() else { return }
    whole.textPosition = CGPoint(x: 20, y: 30)
    CTLineDraw(made, whole)
    sample("line", whole, points)
    position("lineAfter", whole)
    each.textPosition = CGPoint(x: 20, y: 30)
    for (i, run) in runs(made).enumerated() {
        CTRunDraw(run, each, CFRangeMake(0, 0))
        position("after" + String(i), each)
    }
    sample("runs", each, points)
    // Both directions in one line, on a wider bitmap: vav and final nun are plain stems, and only the
    // final nun reaches below the baseline.
    func wide() -> CGContext? {
        guard let context = CGContext(data: nil, width: 320, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            r.record("wideContext", false)
            return nil
        }
        context.saveGState()
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 320, height: 256))
        context.restoreGState()
        return context
    }
    let mixed = line(text("ab \u{05D5}\u{05DF}", font(regular, 128)))
    let spots: [(Double, Double)] = [(71, 100), (101, 100), (210, 100), (222, 100), (244, 100),
                                     (210, 48), (244, 48)]
    guard let wholeMixed = wide(), let eachMixed = wide() else { return }
    wholeMixed.textPosition = CGPoint(x: 16, y: 60)
    CTLineDraw(mixed, wholeMixed)
    sample("mixedLine", wholeMixed, spots)
    position("mixedLineAfter", wholeMixed)
    eachMixed.textPosition = CGPoint(x: 16, y: 60)
    for run in runs(mixed) { CTRunDraw(run, eachMixed, CFRangeMake(0, 0)) }
    sample("mixedRuns", eachMixed, spots)
    // Tabbed, justified and truncated lines: the line's own drawing and its runs'.
    let tall = font(regular, 96)
    func compare(_ name: String, _ made: CTLine, _ spots: [(Double, Double)]) {
        guard let byLine = canvas(), let byRuns = canvas() else { return }
        byLine.textPosition = CGPoint(x: 20, y: 30)
        CTLineDraw(made, byLine)
        sample(name + ".line", byLine, spots)
        position(name + ".lineAfter", byLine)
        byRuns.textPosition = CGPoint(x: 20, y: 30)
        for run in runs(made) { CTRunDraw(run, byRuns, CFRangeMake(0, 0)) }
        sample(name + ".runs", byRuns, spots)
    }
    compare("tabbed", line(text("II\tI", tall)), [(33, 60), (60, 60), (75, 60), (89, 60), (103, 60)])
    if let justified = CTLineCreateJustifiedLine(line(text("I I I", tall)), 1.0, 220) {
        compare("justified", justified, [(33, 60), (86, 60), (130, 60), (140, 60), (227, 60)])
    } else {
        r.record("justified", false)
    }
    let long = line(text("IIIIIIII", tall))
    let token = line(text("H", tall))
    if let cut = CTLineCreateTruncatedLine(long, 130, .end, token) {
        compare("cutEnd", cut, [(33, 60), (60, 60), (86, 50), (108, 50), (108, 63), (130, 50)])
    } else {
        r.record("cutEnd", false)
    }
    if let cut = CTLineCreateTruncatedLine(long, 130, .start, token) {
        compare("cutStart", cut, [(33, 50), (54, 63), (54, 50), (77, 50), (102, 60), (129, 60)])
    } else {
        r.record("cutStart", false)
    }
}
