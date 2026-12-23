// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_quilt_corner_binding(_ r: Recorder) {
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
    let regular = "LiberationSans", bold = "LiberationSans-Bold", gothic = "BIZUDGothic-Regular"
    var registered: [URL] = []
    for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular"] {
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
    for name in [regular, bold, gothic] {
        let made = CTFontCreateWithName(name as CFString, 12, nil)
        if CTFontCopyPostScriptName(made) as String != name {
            r.record("testFontAvailable", false)
            return
        }
    }
    func font(_ name: String, _ size: CGFloat) -> CTFont { CTFontCreateWithName(name as CFString, size, nil) }
    typealias A = [NSAttributedString.Key: Any]
    func key(_ name: CFString) -> NSAttributedString.Key { NSAttributedString.Key(name as String) }
    func text(_ string: String, _ face: CTFont?, _ extra: A = [:]) -> NSMutableAttributedString {
        var attributes = extra
        if let face { attributes[NSAttributedString.Key(kCTFontAttributeName as String)] = face }
        return NSMutableAttributedString(string: string, attributes: attributes)
    }
    func line(_ string: NSAttributedString) -> CTLine {
        CTLineCreateWithAttributedString(string as CFAttributedString)
    }
    func measure(_ name: String, _ made: CTLine) {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(made, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(made)
        r.record(name + ".metrics", [Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(name + ".trailing", Double(CTLineGetTrailingWhitespaceWidth(made)), as: .geometry)
        r.record(name + ".glyphs", CTLineGetGlyphCount(made))
        let height = Double(ascent + descent + leading)
        r.record(name + ".measure", text: TextMeasurement(lines: [
            .init(location: range.location, length: range.length, width: width, height: height)
        ], width: width, height: height))
    }
    func bounds(_ name: String, _ made: CTLine, _ options: CTLineBoundsOptions) {
        let box = CTLineGetBoundsWithOptions(made, options)
        r.record(name, box, as: .geometry)
    }
    // A 256 by 256 white bitmap; points are in its own coordinates, y upward from the bottom.
    func canvas() -> CGContext {
        let context = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.saveGState()
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        context.restoreGState()
        return context
    }
    func draw(_ string: NSAttributedString, _ context: CGContext, _ x: CGFloat = 20, _ y: CGFloat = 80) {
        context.textPosition = CGPoint(x: x, y: y)
        CTLineDraw(line(string), context)
    }
    func pixel(_ context: CGContext, _ x: Int, _ y: Int) -> [Double] {
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (255 - y) * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    // Whether a pixel is at least half covered by a paint other than the white ground.
    func painted(_ context: CGContext, _ x: Int, _ y: Int) -> Bool {
        pixel(context, x, y).prefix(3).min()! < 0.5
    }
    func runs(_ count: Int, _ inside: (Int) -> Bool) -> [[Int]] {
        var found: [[Int]] = []
        var start: Int? = nil
        for index in 0...count {
            if index < count && inside(index) {
                if start == nil { start = index }
            } else if let first = start {
                found.append([first, index - 1])
                start = nil
            }
        }
        return found
    }
    // The painted stretches, first and last pixel, of one column from the bottom upward.
    func column(_ name: String, _ context: CGContext, _ x: Int) {
        r.record(name, runs(256) { painted(context, x, $0) })
    }
    for each in [regular, gothic] {
        let face = font(each, 68)
        for value in [1, -1, 3] {
            let made = line(text("Hq7", face, [key(kCTSuperscriptAttributeName): value]))
            measure(each + String(value), made)
            bounds(each + String(value) + ".path", made, .useGlyphPathBounds)
        }
        let context = canvas()
        draw(text("I", font(each, 160), [key(kCTSuperscriptAttributeName): -1]), context)
        column(each + ".column", context, 42)
    }
}
