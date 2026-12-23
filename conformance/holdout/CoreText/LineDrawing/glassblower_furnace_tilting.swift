// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_glassblower_furnace_tilting(_ r: Recorder) {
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
    func position(_ key: String, _ context: CGContext) {
        r.record(key, context.textPosition, as: .geometry)
    }
    let colorKey = NSAttributedString.Key(kCTForegroundColorAttributeName as String)
    let contextKey = NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String)
    func line(_ text: String, _ font: CTFont, _ extra: [NSAttributedString.Key: Any] = [:]) -> CTLine {
        var attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        for (key, value) in extra { attributes[key] = value }
        return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes) as CFAttributedString)
    }
    guard checkedFont(96) != nil else { return }
    let cases: [(String, CGAffineTransform)] = [
        ("offset", CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: -6, ty: 12)),
        ("leaning", CGAffineTransform(a: 1, b: 0, c: -0.25, d: 1, tx: 0, ty: 0)),
        ("tipped", CGAffineTransform(a: 0.6, b: -0.8, c: 0.8, d: 0.6, tx: 0, ty: 0)),
    ]
    for (name, matrix) in cases {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 96, &copy)
        guard let context = canvas() else { return }
        let drawn = line("H", made)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(drawn, &ascent, &descent, &leading)
        r.record(name + ".bounds", [width, Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(name + ".vertical", [CTFontGetAscent(made), CTFontGetCapHeight(made)], as: .geometry)
        context.textPosition = CGPoint(x: 40, y: 110)
        CTLineDraw(drawn, context)
        position(name + ".position", context)
    }
    guard let font = checkedFont(96), let context = canvas() else { return }
    let text = NSMutableAttributedString(string: "HI", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
    text.addAttribute(colorKey, value: CGColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1), range: NSRange(location: 0, length: 1))
    text.addAttribute(colorKey, value: CGColor(red: 1, green: 0.4, blue: 0, alpha: 1), range: NSRange(location: 1, length: 1))
    context.setTextDrawingMode(.fillClip)
    context.textPosition = CGPoint(x: 30, y: 60)
    CTLineDraw(CTLineCreateWithAttributedString(text as CFAttributedString), context)
    context.setFillColor(red: 0.05, green: 0.9, blue: 0.7, alpha: 0.5)
    context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    sample("pixels", context, [(45, 80), (107, 80), (150, 80)])
}
