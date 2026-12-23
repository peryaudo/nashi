// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_underline_across_two_sizes(_ r: Recorder) {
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
    let made = text("II", font(regular, 48), [key(kCTUnderlineStyleAttributeName): Int(CTUnderlineStyle.single.rawValue)])
    made.addAttribute(key(kCTFontAttributeName), value: font(regular, 128), range: NSRange(location: 1, length: 1))
    let context = canvas()
    draw(made, context)
    column("first", context, 22)
    column("second", context, 37)
    let at = lowest(context, 22)
    row("row", context, at)
    // A small underlined character beside a larger one that is not underlined, or otherwise.
    let style = key(kCTUnderlineStyleAttributeName), shift = key(kCTBaselineOffsetAttributeName)
    let single = Int(CTUnderlineStyle.single.rawValue), thick = Int(CTUnderlineStyle.thick.rawValue)
    let cases: [(String, A, A)] = [("plain", [style: single], [:]),
                                   ("raised", [style: single, shift: 20.0], [:]),
                                   ("lowered", [style: single, shift: -12.0], [:]),
                                   ("otherStyle", [style: single], [style: thick]),
                                   ("otherOffset", [style: single], [style: single, shift: 20.0]),
                                   ("raisedBoth", [style: single, shift: 20.0], [style: single])]
    for (name, small, large) in cases {
        let pair = text("I", font(regular, 48), small)
        pair.append(text("I", font(regular, 128), large))
        let drawn = canvas()
        draw(pair, drawn)
        column(name + ".small", drawn, 22)
        column(name + ".large", drawn, 37)
        row(name + ".row", drawn, lowest(drawn, 22))
    }
    for (name, offset) in [("largeFirst", 0.0), ("largeFirstRaised", 20.0)] {
        let pair = text("I", font(regular, 128))
        pair.append(text("I", font(regular, 48), [style: single, shift: offset]))
        let drawn = canvas()
        draw(pair, drawn)
        column(name + ".small", drawn, 58)
        row(name + ".row", drawn, lowest(drawn, 58))
    }
    for (name, offset) in [("alone", 0.0), ("aloneRaised", 20.0)] {
        let drawn = canvas()
        draw(text("I", font(regular, 48), [style: single, shift: offset]), drawn)
        column(name, drawn, 22)
    }
}
