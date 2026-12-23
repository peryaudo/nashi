// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_mode_painted_clips(_ r: Recorder) {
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
    guard let font = checkedFont(128) else { return }
    let cases: [(String, CGTextDrawingMode)] = [("fill", .fillClip), ("stroke", .strokeClip), ("both", .fillStrokeClip)]
    for item in cases {
        guard let context = canvas() else { return }
        context.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
        context.setStrokeColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        context.setLineWidth(8)
        context.setTextDrawingMode(item.1)
        draw("I", font, [CGPoint(x: 20, y: 30)], context)
        context.setFillColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1)
        context.fill(CGRect(x: 0, y: 80, width: 256, height: 176))
        sample(item.0, context, [(29, 60), (37, 60), (29, 100), (37, 100), (24, 100)])
    }
    guard let colored = canvas() else { return }
    let text = NSMutableAttributedString(string: "II", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
    text.addAttribute(colorKey, value: CGColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1), range: NSRange(location: 0, length: 1))
    text.addAttribute(colorKey, value: CGColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1), range: NSRange(location: 1, length: 1))
    colored.setTextDrawingMode(.fillClip)
    colored.textPosition = CGPoint(x: 20, y: 30)
    CTLineDraw(CTLineCreateWithAttributedString(text as CFAttributedString), colored)
    sample("runs.painted", colored, [(37, 70), (73, 70), (55, 70)])
    // Half alpha, so that what was painted beneath shows through wherever the clip lets the fill in.
    colored.setFillColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 0.5)
    colored.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("runs.filled", colored, [(37, 70), (73, 70), (55, 70)])
    for (name, mode) in [("strokeRuns", CGTextDrawingMode.strokeClip), ("bothRuns", .fillStrokeClip)] {
        guard let context = canvas() else { return }
        context.setStrokeColor(red: 1, green: 0.4, blue: 0, alpha: 1)
        context.setLineWidth(8)
        context.setTextDrawingMode(mode)
        context.textPosition = CGPoint(x: 20, y: 30)
        CTLineDraw(CTLineCreateWithAttributedString(text as CFAttributedString), context)
        let points: [(Double, Double)] = [(31, 70), (37, 70), (67, 70), (73, 70), (55, 70)]
        sample(name + ".painted", context, points)
        context.setFillColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 0.5)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        sample(name + ".filled", context, points)
    }
}
