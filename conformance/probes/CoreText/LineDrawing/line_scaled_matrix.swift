// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_line_scaled_matrix(_ r: Recorder) {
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
    func matrix(_ key: String, _ context: CGContext) {
        let m = context.textMatrix
        r.record(key, [Double(m.a), Double(m.b), Double(m.c), Double(m.d), Double(m.tx), Double(m.ty)], as: .geometry)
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
    guard let font = checkedFont(64), let context = canvas() else { return }
    context.textMatrix = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 20, ty: 30)
    CTLineDraw(line("II", font), context)
    sample("pixels", context, [(37, 70), (55, 70), (73, 70)])
    position("position", context)
    matrix("matrix", context)
    guard let marked = canvas() else { return }
    marked.textMatrix = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 20, ty: 30)
    CTLineDraw(line("T\u{0304}", font), marked)
    sample("mark.pixels", marked, [(12, 131), (30, 131), (50, 131), (70, 131), (25, 122), (50, 122)])
    position("mark.position", marked)
    // A mark placed by glyph offset in a line of a font with a matrix.
    let marked2: [(String, CGAffineTransform, [(Double, Double)])] = [
        ("stretchedFont", CGAffineTransform(a: 2, b: 0, c: 0, d: 1.5, tx: 0, ty: 0),
         [(50, 106), (50, 100), (68, 106), (85, 106), (85, 100)]),
        ("shearedFont", CGAffineTransform(a: 1, b: 0, c: 1, d: 1, tx: 0, ty: 0),
         [(75, 80), (85, 80), (94, 80)]),
    ]
    for (name, matrix, points) in marked2 {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 64, &copy)
        guard let context = canvas() else { return }
        context.textPosition = CGPoint(x: 20, y: 30)
        let drawn = line("T\u{0304}", made)
        CTLineDraw(drawn, context)
        sample(name + ".pixels", context, points)
        r.record(name + ".width", CTLineGetTypographicBounds(drawn, nil, nil, nil), as: .geometry)
    }
    // A line whose two colors split a kerning pair.
    let pair = NSMutableAttributedString(string: "AV", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
    for colored in [false, true] {
        if colored {
            pair.addAttribute(colorKey, value: CGColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1), range: NSRange(location: 0, length: 1))
            pair.addAttribute(colorKey, value: CGColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1), range: NSRange(location: 1, length: 1))
        }
        guard let context = canvas() else { return }
        context.textPosition = CGPoint(x: 20, y: 30)
        let drawn = CTLineCreateWithAttributedString(pair as CFAttributedString)
        CTLineDraw(drawn, context)
        let key = colored ? "pair.colored" : "pair.plain"
        r.record(key + ".width", CTLineGetTypographicBounds(drawn, nil, nil, nil), as: .geometry)
        position(key + ".position", context)
    }
}
