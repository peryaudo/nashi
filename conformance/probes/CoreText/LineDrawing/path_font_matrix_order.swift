// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_path_font_matrix_order(_ r: Recorder) {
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
    func elements(_ key: String, _ path: CGPath?) {
        guard let path else { r.record(key, nil as Int?); return }
        var rows: [[Double]] = []
        var names: [String] = []
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint: names.append("move"); count = 1
            case .addLineToPoint: names.append("line"); count = 1
            case .addQuadCurveToPoint: names.append("quad"); count = 2
            case .addCurveToPoint: names.append("cubic"); count = 3
            case .closeSubpath: names.append("close"); count = 0
            @unknown default: names.append("unknown"); count = 0
            }
            var row: [Double] = []
            for index in 0..<count {
                row.append(Double(element.points[index].x))
                row.append(Double(element.points[index].y))
            }
            rows.append(row)
        }
        r.record(key + ".types", names)
        r.record(key + ".points", rows, as: .geometry)
    }
    func box(_ key: String, _ path: CGPath?) {
        guard let path else { r.record(key, nil as Int?); return }
        r.record(key + ".empty", path.isEmpty)
        if !path.isEmpty { r.record(key, path.boundingBoxOfPath, as: .geometry) }
    }
    guard checkedFont(100) != nil else { return }
    var own = CGAffineTransform(a: 2, b: 0, c: 0, d: 1, tx: 10, ty: 5)
    let font = CTFontCreateWithName("LiberationSans" as CFString, 100, &own)
    var extra = CGAffineTransform(a: 1, b: 0, c: 0, d: 3, tx: 20, ty: 0)
    box("fontOnly", CTFontCreatePathForGlyph(font, glyphs("I", font)[0], nil))
    box("both", CTFontCreatePathForGlyph(font, glyphs("I", font)[0], &extra))
    var stretch = CGAffineTransform(a: 2, b: 0, c: 0, d: 1.5, tx: 0, ty: 0)
    var shifted = CGAffineTransform(a: 2, b: 0, c: 0, d: 1.5, tx: 10, ty: 5)
    for (name, matrix) in [("stretch", stretch), ("shifted", shifted)] {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 64, &copy)
        guard let glyphCanvas = canvas(), let lineCanvas = canvas() else { return }
        draw("II", made, [CGPoint(x: 20, y: 30), CGPoint(x: 100, y: 30)], glyphCanvas)
        sample(name + ".glyphs", glyphCanvas, [(29, 70), (37, 70), (37, 90), (47, 70), (57, 70), (117, 70), (217, 70)])
        let drawn = line("II", made)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(drawn, &ascent, &descent, &leading)
        r.record(name + ".bounds", [width, Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(name + ".ascent", CTFontGetAscent(made), as: .geometry)
        lineCanvas.textPosition = CGPoint(x: 20, y: 30)
        CTLineDraw(drawn, lineCanvas)
        sample(name + ".line", lineCanvas, [(29, 70), (37, 70), (37, 90), (47, 70), (55, 70), (73, 70)])
        position(name + ".position", lineCanvas)
    }
    let others: [(String, CGAffineTransform)] = [
        ("moved", CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 10, ty: 5)),
        ("turned", CGAffineTransform(a: 0.8, b: 0.6, c: -0.6, d: 0.8, tx: 0, ty: 0)),
        ("slanted", CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0)),
        ("raised", CGAffineTransform(a: 1, b: 0.25, c: 0, d: 1, tx: 0, ty: 0)),
    ]
    for (name, matrix) in others {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 64, &copy)
        guard let context = canvas() else { return }
        let drawn = line("II", made)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(drawn, &ascent, &descent, &leading)
        r.record(name + ".bounds", [width, Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(name + ".ascent", CTFontGetAscent(made), as: .geometry)
        r.record(name + ".capHeight", CTFontGetCapHeight(made), as: .geometry)
        context.textPosition = CGPoint(x: 20, y: 100)
        CTLineDraw(drawn, context)
        position(name + ".position", context)
        sample(name + ".pixels", context, [(13, 122), (28, 133), (29, 122), (33, 123), (39, 122), (40, 122), (46, 122), (58, 122)])
    }
    // The other signs of a rotation and of each shear: vertical metrics and line bounds.
    let signs: [(String, CGAffineTransform)] = [
        ("turnedBack", CGAffineTransform(a: 0.8, b: -0.6, c: 0.6, d: 0.8, tx: 0, ty: 0)),
        ("lowered", CGAffineTransform(a: 1, b: -0.25, c: 0, d: 1, tx: 0, ty: 0)),
        ("backslanted", CGAffineTransform(a: 1, b: 0, c: -0.5, d: 1, tx: 0, ty: 0)),
        ("opposed", CGAffineTransform(a: 1, b: -0.25, c: 0.5, d: 1, tx: 0, ty: 0)),
        // Turns beyond 45 degrees in both senses, then each shear, and both, larger than a.
        ("steep", CGAffineTransform(a: 0.6, b: 0.8, c: -0.8, d: 0.6, tx: 0, ty: 0)),
        ("steepBack", CGAffineTransform(a: 0.6, b: -0.8, c: 0.8, d: 0.6, tx: 0, ty: 0)),
        ("raisedFar", CGAffineTransform(a: 1, b: 2, c: 0, d: 1, tx: 0, ty: 0)),
        ("loweredFar", CGAffineTransform(a: 1, b: -2, c: 0, d: 1, tx: 0, ty: 0)),
        ("slantedFar", CGAffineTransform(a: 1, b: 0, c: 2, d: 1, tx: 0, ty: 0)),
        ("backslantedFar", CGAffineTransform(a: 1, b: 0, c: -2, d: 1, tx: 0, ty: 0)),
        ("opposedFar", CGAffineTransform(a: 1, b: -2, c: 0.5, d: 1, tx: 0, ty: 0)),
    ]
    for (name, matrix) in signs {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 64, &copy)
        let drawn = line("II", made)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(drawn, &ascent, &descent, &leading)
        r.record(name + ".bounds", [width, Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(name + ".metrics", [CTFontGetAscent(made), CTFontGetDescent(made), CTFontGetLeading(made), CTFontGetCapHeight(made)], as: .geometry)
    }
    // Flips and a flat matrix: outlines and glyph drawing only.
    let flips: [(String, CGAffineTransform)] = [
        ("flipped", CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 0)),
        ("mirrored", CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 0, ty: 0)),
        ("flat", CGAffineTransform(a: 1, b: 0, c: 0, d: 0, tx: 0, ty: 0)),
    ]
    for (name, matrix) in flips {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 64, &copy)
        box(name + ".box", CTFontCreatePathForGlyph(made, glyphs("I", made)[0], nil))
        guard let context = canvas() else { return }
        draw("I", made, [CGPoint(x: 60, y: 100)], context)
        sample(name + ".pixels", context, [(51, 122), (69, 78), (69, 122)])
    }
    // Fonts that differ in nothing but the translation of their matrix.
    var right = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 10, ty: 5)
    var left = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: -10, ty: 0)
    let plain = CTFontCreateWithName("LiberationSans" as CFString, 64, nil)
    let movedRight = CTFontCreateWithName("LiberationSans" as CFString, 64, &right)
    let movedLeft = CTFontCreateWithName("LiberationSans" as CFString, 64, &left)
    r.record("translation.equalsPlain", movedRight == plain)
    r.record("translation.equalsOther", movedRight == movedLeft)
}
