// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_glyphs_fractional_position(_ r: Recorder) {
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
    draw("I", font, [CGPoint(x: 20.5, y: 30.25)], context)
    sample("pixels", context, [(37, 70), (37, 115), (26, 70), (50, 70)])
    // Where the ink of one glyph lands for fractions of a pixel: the centroid of the ink, less that of the same
    // glyph drawn at whole coordinates, in device pixels.
    func inkCentre(_ context: CGContext) -> (x: Double, y: Double) {
        guard let data = context.data else { return (0, 0) }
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
        return mass > 0 ? (x / mass, y / mass) : (0, 0)
    }
    for (key, scale) in [("origin", CGFloat(1)), ("scaledOrigin", CGFloat(2))] {
        guard let sized = checkedFont(64 / scale) else { return }
        func centre(_ fraction: CGFloat) -> (x: Double, y: Double)? {
            guard let context = canvas() else { return nil }
            context.scaleBy(x: scale, y: scale)
            let place = 100 / scale + fraction
            draw("I", sized, [CGPoint(x: place, y: place)], context)
            return inkCentre(context)
        }
        guard let whole = centre(0) else { return }
        var found: [[Double]] = []
        for fraction: CGFloat in [0.1, 0.25, 0.5, 0.75, 0.9] {
            guard let moved = centre(fraction) else { return }
            found.append([100 + moved.x - whole.x, 100 + moved.y - whole.y])
        }
        r.record(key, found, as: .geometry)
    }
    // The same under other CTMs: each ink centroid less that of the glyph at whole user coordinates, added to the
    // device place of those whole coordinates.
    func placed(_ key: String, _ whole: CGPoint, _ paint: (CGContext, CGFloat) -> Void) {
        var centres: [(x: Double, y: Double)] = []
        for fraction: CGFloat in [0, 0.25, 0.75] {
            guard let context = canvas() else { return }
            paint(context, fraction)
            centres.append(inkCentre(context))
        }
        r.record(key, centres.dropFirst().map { [Double(whole.x) + $0.x - centres[0].x, Double(whole.y) + $0.y - centres[0].y] }, as: .geometry)
    }
    guard let font = checkedFont(64) else { return }
    // Flipped as iOS views are: user (100, 100) is at device (100, 156).
    placed("flippedOrigin", CGPoint(x: 100, y: 156)) { context, fraction in
        context.translateBy(x: 0, y: 256)
        context.scaleBy(x: 1, y: -1)
        draw("I", font, [CGPoint(x: 100 + fraction, y: 100 + fraction)], context)
    }
    // Turned a quarter: user (100, 100) is at device (156, 100).
    placed("turnedOrigin", CGPoint(x: 156, y: 100)) { context, fraction in
        context.translateBy(x: 256, y: 0)
        context.rotate(by: CGFloat.pi / 2)
        draw("I", font, [CGPoint(x: 100 + fraction, y: 100 + fraction)], context)
    }
    // Negative device coordinates, with a glyph whose ink lies wholly inside the bitmap from there.
    placed("negativeOrigin", CGPoint(x: 100, y: 100)) { context, fraction in
        let place = fraction == 0 ? CGPoint(x: 100, y: 100) : CGPoint(x: -2 + fraction, y: -10 + fraction)
        draw("-", font, [place], context)
    }
    // Through a frame whose path starts at a fraction.
    placed("frameOrigin", CGPoint(x: 100, y: 100)) { context, fraction in
        CTFrameDraw(frame("I", font, CGRect(x: 100 + fraction, y: 40 + fraction, width: 120, height: 160)), context)
    }
}
