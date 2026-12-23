// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_mode_clip_joins_glyphs(_ r: Recorder) {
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
    for file in ["LiberationSans-Regular"] {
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
    func checkedFont(_ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName("LiberationSans" as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == "LiberationSans"
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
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
    func sample(_ key: String, _ context: CGContext, _ points: [(Double, Double)]) {
        guard let data = context.data else { r.record(key + ".data", false); return }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let stride = context.bytesPerRow
        let values: [[Double]] = points.map { point in
            let offset = (255 - Int(point.1)) * stride + Int(point.0) * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(key, values, as: .sample)
    }
    let colorKey = NSAttributedString.Key(kCTForegroundColorAttributeName as String)
    let contextKey = NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String)
    func glyphs(_ text: String, _ font: CTFont) -> [CGGlyph] {
        let units = Array(text.utf16)
        var out = [CGGlyph](repeating: 0, count: units.count)
        _ = CTFontGetGlyphsForCharacters(font, units, &out, units.count)
        return out
    }
    func draw(_ text: String, _ font: CTFont, _ positions: [CGPoint], _ context: CGContext) {
        let found = glyphs(text, font)
        CTFontDrawGlyphs(font, found, positions, found.count, context)
    }
    func line(_ text: String, _ font: CTFont, _ extra: [NSAttributedString.Key: Any] = [:]) -> CTLine {
        var attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        for (key, value) in extra { attributes[key] = value }
        return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes) as CFAttributedString)
    }
    func frame(_ text: String, _ font: CTFont, _ rect: CGRect) -> CTFrame {
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        let setter = CTFramesetterCreateWithAttributedString(
            NSAttributedString(string: text, attributes: attributes) as CFAttributedString)
        return CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), CGPath(rect: rect, transform: nil), nil)
    }
    func origins(_ key: String, _ frame: CTFrame) {
        guard let lines = CTFrameGetLines(frame) as? [CTLine], !lines.isEmpty else { r.record(key, 0); return }
        var points = [CGPoint](repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), &points)
        r.record(key, points.map { [Double($0.x), Double($0.y)] }, as: .geometry)
    }
    guard let font = checkedFont(128), let context = canvas() else { return }
    context.setTextDrawingMode(.clip)
    draw("II", font, [CGPoint(x: 20, y: 30), CGPoint(x: 100, y: 30)], context)
    context.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("pixels", context, [(37, 70), (117, 70), (77, 70)])
    guard let small = checkedFont(64), let colored = canvas(), let framed = canvas() else { return }
    let text = NSMutableAttributedString(string: "II", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
    text.addAttribute(colorKey, value: CGColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1), range: NSRange(location: 0, length: 1))
    text.addAttribute(colorKey, value: CGColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1), range: NSRange(location: 1, length: 1))
    colored.setTextDrawingMode(.clip)
    colored.textPosition = CGPoint(x: 20, y: 30)
    CTLineDraw(CTLineCreateWithAttributedString(text as CFAttributedString), colored)
    colored.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    colored.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("twoColors", colored, [(37, 70), (73, 70), (55, 70)])
    framed.setTextDrawingMode(.clip)
    CTFrameDraw(frame("I\nL", small, CGRect(x: 30, y: 40, width: 180, height: 160)), framed)
    framed.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    framed.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("frame", framed, [(39, 165), (38, 90), (100, 100)])
    // A call without any outline: a space glyph, and a count of 0.
    for (name, count) in [("spaceGlyph", 1), ("countZero", 0)] {
        guard let context = canvas() else { return }
        context.setTextDrawingMode(.clip)
        CTFontDrawGlyphs(font, glyphs(" ", font), [CGPoint(x: 20, y: 30)], count, context)
        context.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        sample(name, context, [(37, 70), (200, 200)])
    }
    // Drawing invisibly after a clip was made.
    guard let kept = canvas() else { return }
    kept.setTextDrawingMode(.clip)
    draw("I", font, [CGPoint(x: 20, y: 30)], kept)
    kept.setTextDrawingMode(.invisible)
    draw("I", font, [CGPoint(x: 100, y: 30)], kept)
    kept.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    kept.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("thenInvisible", kept, [(37, 70), (117, 70), (200, 200)])
    // Two ranges that differ only in a color attribute that the context's color overrides.
    guard let same = canvas() else { return }
    let shared = NSMutableAttributedString(string: "II", attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): font, contextKey: true,
    ])
    shared.addAttribute(colorKey, value: CGColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1), range: NSRange(location: 0, length: 1))
    shared.addAttribute(colorKey, value: CGColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1), range: NSRange(location: 1, length: 1))
    same.setTextDrawingMode(.clip)
    same.textPosition = CGPoint(x: 20, y: 30)
    CTLineDraw(CTLineCreateWithAttributedString(shared as CFAttributedString), same)
    same.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    same.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("contextColorRanges", same, [(37, 70), (73, 70), (55, 70)])
}
