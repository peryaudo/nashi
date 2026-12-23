// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_underline_under_scaling(_ r: Recorder) {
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
    let attributes: A = [key(kCTUnderlineStyleAttributeName): 1]
    let byMatrix = canvas()
    byMatrix.textMatrix = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 20, ty: 80)
    CTLineDraw(line(text("I", font(regular, 64), attributes)), byMatrix)
    column("textMatrix.column", byMatrix, 23)
    row("textMatrix.row", byMatrix, lowest(byMatrix, 23))
    let byContext = canvas()
    byContext.scaleBy(x: 1.5, y: 2)
    byContext.textPosition = CGPoint(x: 20, y: 40)
    CTLineDraw(line(text("I", font(regular, 64), attributes)), byContext)
    column("context.column", byContext, 32)
    row("context.row", byContext, lowest(byContext, 32))
    let matrices: [(String, CGFloat)] = [("translated", 1), ("matrix15", 1.5), ("matrix3", 3)]
    for (name, scale) in matrices {
        let context = canvas()
        context.textMatrix = CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: 20, ty: 80)
        CTLineDraw(line(text("I", font(regular, 64), attributes)), context)
        column(name + ".column", context, 23)
        row(name + ".row", context, lowest(context, 23))
    }
    let doubled = canvas()
    doubled.scaleBy(x: 2, y: 2)
    doubled.textPosition = CGPoint(x: 10, y: 40)
    CTLineDraw(line(text("I", font(regular, 64), attributes)), doubled)
    column("context2.column", doubled, 23)
    row("context2.row", doubled, lowest(doubled, 23))
    // Uneven scales of the context; the text position (10, 40) falls on whole device pixels under each.
    let scales: [(CGFloat, CGFloat)] = [(1, 2), (2, 1), (1.5, 1), (2, 1.5), (3, 2)]
    for (sx, sy) in scales {
        for size in [40, 64, 128] {
            let context = canvas()
            context.scaleBy(x: sx, y: sy)
            context.textPosition = CGPoint(x: 10, y: 40)
            CTLineDraw(line(text("I", font(regular, CGFloat(size)), attributes)), context)
            column("ctm" + String(Double(sx)) + "x" + String(Double(sy)) + ".size" + String(size), context, Int(10 * sx) + 3)
        }
    }
    // A wider canvas: with no paint for the glyphs only the underline shows. Each entry of "rows" is
    // [first row, last row, then the first and last pixel of every painted run] of equal adjacent rows.
    func underline(_ name: String, _ string: NSAttributedString, _ sx: CGFloat, _ sy: CGFloat) {
        let context = CGContext(data: nil, width: 384, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 384, height: 256))
        context.scaleBy(x: sx, y: sy)
        context.textPosition = CGPoint(x: 4, y: 30)
        CTLineDraw(line(string), context)
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        let stride = context.bytesPerRow
        func dark(_ x: Int, _ y: Int) -> Bool { bytes[(255 - y) * stride + x * 4] < 128 }
        let height = Int(45 * sy)
        r.record(name + ".column", runs(height) { dark(Int(6 * sx), $0) })
        var groups: [[Int]] = []
        for y in 0..<height {
            let found = runs(384) { dark($0, y) }.flatMap { $0 }
            if found.isEmpty { continue }
            if let last = groups.last, last[1] == y - 1, Array(last.dropFirst(2)) == found {
                groups[groups.count - 1][1] = y
            } else {
                groups.append([y, y] + found)
            }
        }
        r.record(name + ".rows", groups)
    }
    let single = CTUnderlineStyle.single.rawValue
    let variants: [(String, String, Int32, Double)] = [("thick", "I I", 2, 0), ("double", "I I", 9, 0),
                                                       ("dot", "III", single | CTUnderlineStyleModifiers.patternDot.rawValue, 0),
                                                       ("dash", "III", single | CTUnderlineStyleModifiers.patternDash.rawValue, 0),
                                                       ("raised", "I I", single, 10), ("lowered", "I I", single, -10),
                                                       ("descenders", "gyp", single, 0)]
    let contextScales: [(CGFloat, CGFloat)] = [(2, 2), (3, 3), (1, 2)]
    for (face, faceName) in [(regular, "regular"), (gothic, "gothic")] {
        for size in [40, 64] {
            for (sx, sy) in contextScales {
                for (name, words, raw, offset) in variants {
                    var extra: A = [key(kCTUnderlineStyleAttributeName): Int(raw),
                                    key(kCTForegroundColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 0),
                                    key(kCTUnderlineColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 1)]
                    if offset != 0 { extra[key(kCTBaselineOffsetAttributeName)] = offset }
                    underline("clear." + faceName + String(size) + ".ctm" + String(Int(sx)) + "x" + String(Int(sy)) + "." + name,
                              text(words, font(face, CGFloat(size)), extra), sx, sy)
                }
            }
        }
    }
    // The double line without a line bit, and multiples, under even scales.
    for (face, faceName) in [(regular, "regular"), (gothic, "gothic")] {
        for (sx, sy) in [(CGFloat(2), CGFloat(2)), (3, 3)] {
            for raw in [8, 3, 5, 10] {
                underline("clear." + faceName + "40.ctm" + String(Int(sx)) + "x" + String(Int(sy)) + ".raw" + String(raw),
                          text("I I", font(face, 40), [key(kCTUnderlineStyleAttributeName): raw,
                                                       key(kCTForegroundColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 0),
                                                       key(kCTUnderlineColorAttributeName): CGColor(red: 0, green: 0, blue: 0, alpha: 1)]),
                          sx, sy)
            }
        }
    }
}
