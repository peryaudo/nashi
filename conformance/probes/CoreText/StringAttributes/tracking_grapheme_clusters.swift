// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_tracking_grapheme_clusters(_ r: Recorder) {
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
    func offsets(_ name: String, _ made: CTLine, _ count: Int) {
        r.record(name + ".offsets", (0...count).map { Double(CTLineGetOffsetForStringIndex(made, $0, nil)) }, as: .geometry)
    }
    let face = font(regular, 40)
    let samples = [("macron", "T\u{0304}a"), ("acute", "e\u{0301}x"), ("returns", "a\r\nb")]
    for (name, each) in samples {
        measure(name + ".plain", line(text(each, face)))
        let made = line(text(each, face, [key(kCTTrackingAttributeName): 10.0]))
        measure(name + ".tracked", made)
        offsets(name, made, each.utf16.count)
    }
    // U+20B9F is a surrogate pair that BIZ UDGothic covers.
    let japanese = font(gothic, 40)
    let pair = "a\u{20B9F}b"
    measure("surrogates.plain", line(text(pair, japanese)))
    let spaced = line(text(pair, japanese, [key(kCTTrackingAttributeName): 10.0]))
    measure("surrogates.tracked", spaced)
    offsets("surrogates", spaced, pair.utf16.count)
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
    // Where the ink of each horizontal band lies, as [first row, last row, first column, last column]
    // from the bottom upward, so that a mark clear of its base has a band of its own.
    func ink(_ name: String, _ context: CGContext) {
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        var bands: [[Int]] = []
        var previous = -2
        for y in 0..<256 {
            let start = (255 - y) * context.bytesPerRow
            var first = -1, last = -1
            for x in 0..<256 where bytes[start + x * 4] < 128 {
                if first < 0 { first = x }
                last = x
            }
            if first < 0 { continue }
            if y == previous + 1 {
                let band = bands[bands.count - 1]
                bands[bands.count - 1] = [band[0], y, min(band[2], first), max(band[3], last)]
            } else {
                bands.append([y, y, first, last])
            }
            previous = y
        }
        r.record(name, bands)
    }
    // "T" with a macron and "x" with a circumflex have no precomposed character.
    for (name, each) in [("macron", "T\u{0304}a"), ("circumflex", "x\u{0302}a")] {
        let cases: [(String, NSAttributedString.Key, Int, Int)] = [("tracking", key(kCTTrackingAttributeName), 0, 3),
                                                                  ("kern", key(kCTKernAttributeName), 0, 3),
                                                                  ("kernOnBase", key(kCTKernAttributeName), 0, 1),
                                                                  ("kernOnMark", key(kCTKernAttributeName), 1, 1)]
        var made: [(String, NSAttributedString)] = [("untracked", text(each, font(regular, 100)))]
        for (spacing, attribute, location, length) in cases {
            let string = text(each, font(regular, 100))
            string.addAttribute(attribute, value: 30.0, range: NSRange(location: location, length: length))
            made.append((spacing, string))
        }
        for (spacing, string) in made {
            let context = canvas()
            draw(string, context)
            ink(name + "." + spacing + ".ink", context)
            bounds(name + "." + spacing + ".path", line(string), .useGlyphPathBounds)
        }
    }
}
