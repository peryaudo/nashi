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
    // The mark's origin, from the centroid of the ink: the line's ink less that of the T drawn alone is the
    // mark's, and the same mark drawn alone at a known position gives the centroid's place about its origin.
    func ink(_ context: CGContext) -> (mass: Double, x: Double, y: Double) {
        guard let data = context.data else { return (0, 0, 0) }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let stride = context.bytesPerRow
        var mass = 0.0, x = 0.0, y = 0.0
        for row in 0..<256 {
            for column in 0..<256 {
                let weight = Double(255 - Int(bytes[row * stride + column * 4])) / 255
                mass += weight
                x += weight * (Double(column) + 0.5)
                y += weight * (255.5 - Double(row))
            }
        }
        return (mass, x, y)
    }
    let placed: [(String, CGAffineTransform)] = [
        ("markPlain", .identity),
        ("markStretched", CGAffineTransform(a: 2, b: 0, c: 0, d: 1.5, tx: 0, ty: 0)),
        ("markSheared", CGAffineTransform(a: 1, b: 0, c: 1, d: 1, tx: 0, ty: 0)),
        ("markBacksheared", CGAffineTransform(a: 1, b: 0, c: -0.5, d: 1, tx: 0, ty: 0)),
        ("markTurned", CGAffineTransform(a: 0.8, b: 0.6, c: -0.6, d: 0.8, tx: 0, ty: 0)),
        ("markRaised", CGAffineTransform(a: 1, b: 0.25, c: 0, d: 1, tx: 0, ty: 0)),
        ("markLowered", CGAffineTransform(a: 1, b: -0.25, c: 0, d: 1, tx: 0, ty: 0)),
    ]
    // Points at least a pixel from every edge: inside the mark, then around it. For the two shears of b alone,
    // the points tell the offset's y taking b times its x not at all, once or twice from it taking b times its own y.
    let markPoints: [String: [(Double, Double)]] = [
        "markPlain": [(92, 129), (98, 129), (106, 130), (109, 129), (88, 129), (98, 133), (98, 126)],
        "markStretched": [(103, 154), (117, 154), (133, 156), (137, 154), (99, 154), (117, 159), (117, 150)],
        "markSheared": [(151, 129), (158, 129), (166, 130), (169, 129), (147, 129), (158, 133), (158, 126)],
        "markBacksheared": [(62, 129), (68, 129), (75, 130), (80, 129), (58, 129), (68, 133), (68, 126)],
        "markTurned": [(53, 122), (58, 125), (64, 129), (67, 132), (50, 119), (56, 128), (60, 122)],
        "markRaised": [(99, 133), (93, 118), (106, 121), (86, 149)],
        "markLowered": [(92, 129), (92, 136), (92, 141), (106, 125), (106, 133), (106, 138), (114, 149)],
    ]
    for (name, matrix) in placed {
        var copy = matrix
        let made = CTFontCreateWithName("LiberationSans" as CFString, 64, &copy)
        guard let whole = canvas(), let base = canvas(), let alone = canvas() else { return }
        let start = CGPoint(x: 80, y: 80)
        let known = CGPoint(x: 120, y: 120)
        whole.textPosition = start
        CTLineDraw(line("T\u{0304}", made), whole)
        sample(name + ".pixels", whole, markPoints[name] ?? [])
        draw("T", made, [start], base)
        draw("\u{0304}", made, [known], alone)
        let all = ink(whole), letter = ink(base), mark = ink(alone)
        let mass = all.mass - letter.mass
        guard mass > 1, mark.mass > 1 else { r.record(name + ".inkFound", false); continue }
        let originX = (all.x - letter.x) / mass - mark.x / mark.mass + Double(known.x - start.x)
        let originY = (all.y - letter.y) / mass - mark.y / mark.mass + Double(known.y - start.y)
        r.record(name + ".origin", [originX, originY], as: .geometry)
        // Near 1 when the mark's ink lies apart from the letter's and inside the bitmap.
        r.record(name + ".inkRatio", mass / mark.mass, as: .geometry)
    }
}
