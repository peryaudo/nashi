// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_underline_beside_descenders(_ r: Recorder) {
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
    func row(_ name: String, _ context: CGContext, _ y: Int) {
        r.record(name, runs(256) { painted(context, $0, y) })
    }
    // The middle of the lowest painted stretch of a column, or 0 when the column is white.
    func lowest(_ context: CGContext, _ x: Int) -> Int {
        guard let first = runs(256, { painted(context, x, $0) }).first else { return 0 }
        return (first[0] + first[1]) / 2
    }
    let made = text("gyp", font(regular, 128), [key(kCTUnderlineStyleAttributeName): 1])
    let context = canvas()
    draw(made, context)
    row("row", context, lowest(context, 22))
    column("column", context, 22)
    let styles: [(String, CTUnderlineStyle)] = [("single", .single), ("thick", .thick), ("double", .double)]
    for (style, value) in styles {
        let attributes: A = [key(kCTUnderlineStyleAttributeName): Int(value.rawValue)]
        let reference = canvas()
        draw(text("I", font(regular, 128), attributes), reference)
        let stretches = runs(80) { painted(reference, 23, $0) }
        r.record(style + ".solid", stretches)
        // Two heights of each stroke: its first and its last painted row.
        let heights = stretches.flatMap { $0[0] == $0[1] ? [$0[0]] : $0 }
        for words in ["gyp", "jq", "aga"] {
            let drawn = canvas()
            draw(text(words, font(regular, 128), attributes), drawn)
            for (index, height) in heights.enumerated() {
                row(words + "." + style + ".row" + String(index), drawn, height)
            }
        }
    }
    // With no paint for the glyphs, a row holds underline pixels only.
    for (style, value) in styles {
        let attributes: A = [key(kCTUnderlineStyleAttributeName): Int(value.rawValue),
                             key(kCTForegroundColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 0),
                             key(kCTUnderlineColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 1)]
        let reference = canvas()
        draw(text("I", font(regular, 128), attributes), reference)
        let stretches = runs(80) { painted(reference, 23, $0) }
        r.record(style + ".clear.solid", stretches)
        let heights = stretches.flatMap { $0[0] == $0[1] ? [$0[0]] : $0 }
        for words in ["gyp", "jq", "aga"] {
            let drawn = canvas()
            draw(text(words, font(regular, 128), attributes), drawn)
            for (index, height) in heights.enumerated() {
                row(words + "." + style + ".clear.row" + String(index), drawn, height)
            }
        }
    }
    // The shortest piece kept beside a gap. Kerning the "I" of "Ig" changes the piece before the gap;
    // kerning the first "g" of "gg" changes the piece between the two gaps, in steps of one point.
    // Each entry is the kern, then the first and last pixel of every painted run of one underline row.
    let sweeps: [(String, ClosedRange<Int>)] = [("Ig", -44 ... -14), ("gg", -18 ... 18)]
    for (style, value) in [("single", CTUnderlineStyle.single), ("thick", CTUnderlineStyle.thick)] {
        let reference = canvas()
        draw(text("I", font(regular, 128), [key(kCTUnderlineStyleAttributeName): Int(value.rawValue)]), reference)
        let height = lowest(reference, 23)
        r.record(style + ".piece.height", height)
        for (words, kerns) in sweeps {
            var found: [[Int]] = []
            for kern in kerns {
                let string = text(words, font(regular, 128), [key(kCTUnderlineStyleAttributeName): Int(value.rawValue),
                                                              key(kCTForegroundColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 0),
                                                              key(kCTUnderlineColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 1)])
                string.addAttribute(key(kCTKernAttributeName), value: Double(kern), range: NSRange(location: 0, length: 1))
                let drawn = canvas()
                draw(string, drawn)
                found.append([kern] + runs(256) { painted(drawn, $0, height) }.flatMap { $0 })
            }
            r.record(words + "." + style + ".piece", found)
        }
    }
}
