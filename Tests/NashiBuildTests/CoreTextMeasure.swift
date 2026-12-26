// SPDX-License-Identifier: Apache-2.0

import CoreText
import CoreGraphics
import Foundation
import UIKit

// Expectations come from Liberation Sans design units and assumptions A1-A4
// in docs/spec/CoreText/LineMeasure.md. This is a target-only test.
func testMeasurement() {
    // Compiles only while CTFontOrientation is an enum with these cases, as app code switches over it.
    func caseNumber(_ orientation: CTFontOrientation) -> Int {
        switch orientation {
        case .default: return 0
        case .horizontal: return 1
        case .vertical: return 2
        @unknown default: return -1
        }
    }
    precondition([0, 1, 2, 3].map { caseNumber(CTFontOrientation(rawValue: $0)!) } == [0, 1, 2, -1])
    precondition(CTFontManagerScope(rawValue: UInt32.max)?.rawValue == UInt32.max)
    let scopes: [CTFontManagerScope] = [.none, .process, .persistent, .user]
    precondition(Set(scopes).count == 3)
    precondition(scopes.map { $0.rawValue } == [0, 1, 2, 2])
    precondition(scopes.allSatisfy { CTFontManagerScope(rawValue: $0.rawValue)?.hashValue == $0.hashValue })
    precondition(CommandLine.arguments.count == 3)
    let fallback = CTFontCreateWithName("MissingFont", 17, nil)
    precondition(CTFontCopyPostScriptName(fallback) == "Helvetica")
    precondition(CTFontCopyFamilyName(fallback) == "Helvetica")
    // Its descriptor names it and makes it again.
    for name in ["MissingFont", "Helvetica"] {
        let font = CTFontCreateWithName(name as CFString, 17, nil)
        let descriptor = CTFontCopyFontDescriptor(font)
        precondition(CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String == "Helvetica")
        let again = CTFontCreateWithFontDescriptor(descriptor, 0, nil)
        precondition(CTFontCopyPostScriptName(again) == "Helvetica" && CTFontGetSize(again) == 17)
        precondition(CTFontGetAscent(again) == CTFontGetAscent(font))
        precondition(CTFontGetDescent(again) == CTFontGetDescent(font))
    }
    precondition(UIFont(name: "LiberationSans", size: 17) == nil)
    precondition(UIFont.systemFont(ofSize: 17).pointSize == 17)
    precondition(UIFont.boldSystemFont(ofSize: 17).pointSize == 17)
    var sourceDirectory = URL(fileURLWithPath: #filePath)
    for _ in 0..<3 { sourceDirectory.deleteLastPathComponent() }
    let bundledFont = sourceDirectory.appendingPathComponent("conformance/fonts/BIZUDGothic-Regular.ttf")
    precondition(bundledFont.path == CommandLine.arguments[2], bundledFont.path)
    precondition(FileManager.default.fileExists(atPath: bundledFont.path), bundledFont.path)
    precondition(CTFontManagerRegisterFontsForURL(bundledFont, .process, nil))
    let bundled = CTFontCreateWithName("BIZUDGothic-Regular", 14.4, nil)
    precondition(CTFontCopyPostScriptName(bundled) == "BIZUDGothic-Regular", CTFontCopyPostScriptName(bundled))
    let bundledText = NSAttributedString(string: "Hi\nYo", attributes: [NSAttributedString.Key(kCTFontAttributeName): bundled])
    let bundledSetter = CTFramesetterCreateWithAttributedString(bundledText)
    let bundledSize = CTFramesetterSuggestFrameSizeWithConstraints(bundledSetter, CFRangeMake(0, 0), nil,
        CGSize(width: 100, height: 0), nil)
    precondition(abs(bundledSize.width - 14.4) < 0.000001 && bundledSize.height == 30)
    let bundledFrame = CTFramesetterCreateFrame(bundledSetter, CFRangeMake(0, 0),
        CGPath(rect: CGRect(origin: .zero, size: bundledSize), transform: nil), nil)
    precondition(CTFrameGetVisibleStringRange(bundledFrame).length == 5)
    var origins = [CGPoint.zero, CGPoint.zero]
    origins.withUnsafeMutableBufferPointer {
        CTFrameGetLineOrigins(bundledFrame, CFRangeMake(0, 0), $0.baseAddress!)
    }
    precondition(origins == [CGPoint(x: 0, y: 17), CGPoint(x: 0, y: 2)])
    // A frame in a path other than a rectangle, as the CoreText/Typesetter probe
    // shape_diamond_and_oval records it for this circle.
    let circle = CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 120, height: 120), transform: nil)
    let solid = NSAttributedString(string: String(repeating: "a", count: 200),
        attributes: [NSAttributedString.Key(kCTFontAttributeName): CTFontCreateWithName("BIZUDGothic-Regular", 20, nil)])
    let circleFrame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(solid), CFRangeMake(0, 0),
        circle, nil)
    precondition(CTFrameGetPath(circleFrame) === circle)
    precondition((CTFrameGetLines(circleFrame) as! [CTLine]).map {
        [CTLineGetStringRange($0).location, CTLineGetStringRange($0).length]
    } == [[0, 8], [8, 11], [19, 11], [30, 8]])
    // ICU line boundaries keep a numeric expression together when the earlier
    // space offers a break. The width would otherwise admit its first separator.
    for (text, width) in [("x 2026-12-19", 51.0), ("x 12/34", 37.0)] {
        let numberText = NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName): bundled])
        let numberSetter = CTFramesetterCreateWithAttributedString(numberText)
        let numberFrame = CTFramesetterCreateFrame(numberSetter, CFRangeMake(0, 0),
            CGPath(rect: CGRect(x: 0, y: 0, width: width, height: 200), transform: nil), nil)
        let numberLines = CTFrameGetLines(numberFrame) as! [CTLine]
        precondition(numberLines.count > 1)
        precondition(CTLineGetStringRange(numberLines[0]).length == 2)
        precondition(CTFrameGetVisibleStringRange(numberFrame).length == text.utf16.count)
    }
    let url = URL(fileURLWithPath: CommandLine.arguments[1])
    precondition(CTFontManagerRegisterFontsForURL(url, .process, nil))
    let font = CTFontCreateWithName("LiberationSans", 16, nil)
    precondition(CTFontCopyPostScriptName(font) == "LiberationSans", CTFontCopyPostScriptName(font))
    precondition(CTFontGetUnitsPerEm(font) == 2048)
    precondition(CTFontGetAscent(font) == 1854.0 / 128)
    precondition(CTFontGetDescent(font) == 434.0 / 128)
    precondition(CTFontGetLeading(font) == 67.0 / 128)

    func attributed(_ text: String) -> CFAttributedString {
        NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName): font])
    }
    func line(_ text: String) -> CTLine {
        CTLineCreateWithAttributedString(attributed(text))
    }
    func width(_ text: String) -> Double {
        CTLineGetTypographicBounds(line(text), nil, nil, nil)
    }
    for (pair, expected, adjustment) in [("AV", 20.15625, 1.1875), ("To", 16.8984375, 1.7734375),
                                          ("11", 16.609375, 1.1875), ("Wa", 23.40625, 0.59375)] {
        precondition(width(pair) == expected)
        precondition(pair.map { width(String($0)) }.reduce(0, +) - width(pair) == adjustment)
        precondition(CTLineGetGlyphCount(line(pair)) == 2)
    }
    var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
    precondition(CTLineGetTypographicBounds(line("AV"), &ascent, &descent, &leading) == 20.15625)
    precondition(ascent == CTFontGetAscent(font) && descent == CTFontGetDescent(font) && leading == CTFontGetLeading(font))
    precondition(width("P") + width(" ") + width("A") - width("P A") == 150.0 / 128)
    for text in ["fi", "office"] {
        precondition(CTLineGetGlyphCount(line(text)) == text.count)
    }
    let setter = CTFramesetterCreateWithAttributedString(attributed("AV AV AV"))
    var fit = CFRangeMake(-1, -1)
    let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, CFRangeMake(0, 0), nil,
        CGSize(width: 21, height: CGFloat.greatestFiniteMagnitude), &fit)
    precondition(fit.location == 0 && fit.length == 8)
    precondition(size.width == 20.15625)
    let path = CGPath(rect: CGRect(origin: .zero, size: size), transform: nil)
    let frame = CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), path, nil)
    let lines = CTFrameGetLines(frame) as! [CTLine]
    precondition(lines.count == 3)
    for (index, line) in lines.enumerated() {
        let location = index * 3
        let length = index == 2 ? 2 : 3
        let range = CTLineGetStringRange(line)
        precondition(range.location == location && range.length == length)
        precondition(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line) == 20.15625)
    }
    precondition(CTFrameGetVisibleStringRange(frame).length == 8)
    // A line keeps the kerning of its trailing space with the next line's first glyph.
    precondition(lines.map { CTLineGetTrailingWhitespaceWidth($0) } == [3.5625, 3.5625, 0])
    precondition(width(" ") == 569.0 / 128)

    // A4: the fitting width excludes trailing whitespace before shaping, so
    // the P-space pair adjustment cannot make the preceding word too narrow.
    let stopWidth = width("STOP")
    let stopSetter = CTFramesetterCreateWithAttributedString(attributed("STOP A"))
    let stopSize = CTFramesetterSuggestFrameSizeWithConstraints(stopSetter, CFRangeMake(0, 0), nil,
        CGSize(width: CGFloat(stopWidth), height: 0), &fit)
    precondition(fit.location == 0 && fit.length == 6)
    precondition(stopSize.width == CGFloat(stopWidth))
    let stopFrame = CTFramesetterCreateFrame(stopSetter, CFRangeMake(0, 0),
        CGPath(rect: CGRect(origin: .zero, size: stopSize), transform: nil), nil)
    let stopLines = CTFrameGetLines(stopFrame) as! [CTLine]
    precondition(stopLines.count == 2)
    precondition(CTLineGetStringRange(stopLines[0]).location == 0 && CTLineGetStringRange(stopLines[0]).length == 5)
    precondition(CTFrameGetVisibleStringRange(stopFrame).length == 6)

    // A tab moves to the next of twelve stops 28 points apart and has no width past them
    // (docs/spec/CoreText/Truncation.md, "Tabs").
    let letter = width("A")
    let tabbed = line("A\tB")
    precondition(width("A\tB") == 28 + width("B"))
    precondition(CTLineGetGlyphCount(tabbed) == 3 && CTLineGetStringRange(tabbed).length == 3)
    precondition(CTLineGetOffsetForStringIndex(tabbed, 1, nil) == CGFloat(letter))
    precondition(CTLineGetOffsetForStringIndex(tabbed, 2, nil) == 28)
    precondition(CTLineGetTrailingWhitespaceWidth(tabbed) == 0)
    precondition(width("A\t") == 28 && CTLineGetTrailingWhitespaceWidth(line("A\t")) == 28 - letter)
    precondition(width(String(repeating: "\t", count: 12)) == 336)
    precondition(width(String(repeating: "\t", count: 13)) == 336)
    let tabSetter = CTFramesetterCreateWithAttributedString(attributed("A\tB"))
    let tabSize = CTFramesetterSuggestFrameSizeWithConstraints(tabSetter, CFRangeMake(0, 0), nil,
        CGSize(width: 100, height: 0), &fit)
    precondition(fit.location == 0 && fit.length == 3 && tabSize.width == CGFloat(28 + width("B")))
    let tabFrame = CTFramesetterCreateFrame(tabSetter, CFRangeMake(0, 0),
        CGPath(rect: CGRect(x: 0, y: 0, width: 100, height: 100), transform: nil), nil)
    let tabLines = CTFrameGetLines(tabFrame) as! [CTLine]
    precondition(tabLines.count == 1 && CTLineGetOffsetForStringIndex(tabLines[0], 2, nil) == 28)

    precondition(CTFontManagerUnregisterFontsForURL(url, .process, nil))
    precondition(CTFontCopyPostScriptName(CTFontCreateWithName("LiberationSans", 16, nil)) == "Helvetica")
    precondition(width("AV") == 20.15625, "a font made before keeps its face")
    precondition(CTFontManagerRegisterFontsForURL(url, .process, nil))
    precondition(CTFontCopyPostScriptName(CTFontCreateWithName("LiberationSans", 16, nil)) == "LiberationSans")
}
// The answers to inputs no golden records (docs/spec/CoreText/LinePositions.md, "Not probed").
func testPositionExtremes() {
    let url = URL(fileURLWithPath: CommandLine.arguments[1])
    _ = CTFontManagerRegisterFontsForURL(url, .process, nil)
    let font = CTFontCreateWithName("LiberationSans", 16, nil)
    let line = CTLineCreateWithAttributedString(
        NSAttributedString(string: "AB", attributes: [NSAttributedString.Key(kCTFontAttributeName): font]))
    let width = CTLineGetTypographicBounds(line, nil, nil, nil)
    precondition(CTLineGetOffsetForStringIndex(line, Int.min, nil) == 0)
    precondition(CTLineGetOffsetForStringIndex(line, Int.max, nil) == width)
    for (x, index) in [(-CGFloat.infinity, 0), (CGFloat.nan, 2), (CGFloat.infinity, 2)] {
        precondition(CTLineGetStringIndexForPosition(line, CGPoint(x: x, y: CGFloat.nan)) == index, "\(x)")
    }
    for (factor, flushWidth, offset) in [
        (1, -Double.infinity, 0.0), (-CGFloat.infinity, 100, 0), (CGFloat.infinity, 100, 100 - width),
        (0.5, Double.infinity, Double.infinity), (CGFloat.nan, -1, 0),
    ] {
        precondition(CTLineGetPenOffsetForFlush(line, factor, flushWidth) == offset, "\(factor) \(flushWidth)")
    }
    for (factor, flushWidth) in [(CGFloat.nan, 100.0), (1, Double.nan), (0, Double.infinity)] {
        precondition(CTLineGetPenOffsetForFlush(line, factor, flushWidth).isNaN, "\(factor) \(flushWidth)")
    }
}
// The marks of bounds_hanging_punctuation_latin, which cannot run on the target: one of its lines
// needs a font fallback. The x and width of each are those its golden records.
func testHangingMarks() {
    let url = URL(fileURLWithPath: CommandLine.arguments[2])
    _ = CTFontManagerRegisterFontsForURL(url, .process, nil)
    let font = CTFontCreateWithName("BIZUDGothic-Regular", 20, nil)
    precondition(CTFontCopyPostScriptName(font) == "BIZUDGothic-Regular")
    for (text, x, width) in [
        (".ab.", 0.0, 30.0), (",ab,", 0, 30), ("-ab-", 0, 30), ("\"ab\"", 10, 20), ("'ab'", 10, 20),
        ("\u{201C}ab\u{201D}", 20, 20), ("\u{201D}ab\u{201C}", 0, 40), ("\u{2018}ab\u{2019}", 20, 20),
        ("\u{2019}ab\u{2018}", 20, 20), ("\u{201A}ab\u{201A}", 10, 30), ("\u{201E}ab\u{201E}", 10, 30),
        ("\u{AB}ab\u{BB}", 10, 20), ("\u{BB}ab\u{AB}", 10, 20), ("\u{2039}ab\u{203A}", 10, 20),
        ("\u{203A}ab\u{2039}", 10, 20), ("\u{2010}ab\u{2010}", 0, 40), ("\u{2013}ab\u{2013}", 0, 40),
        ("\u{2014}ab\u{2014}", 0, 40), ("\u{2015}ab\u{2015}", 0, 60), ("*ab*", 0, 40),
    ] {
        let line = CTLineCreateWithAttributedString(
            NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName): font]))
        let bounds = CTLineGetBoundsWithOptions(line, .useHangingPunctuation)
        precondition(bounds.origin.x == x && bounds.size.width == width, "\(text) \(bounds)")
    }
}
// The answer of unregister_twice (docs/spec/CoreText/FontRegistration.md, U13).
func testUnregisterTwice() {
    let url = URL(fileURLWithPath: CommandLine.arguments[1])
    precondition(CTFontManagerRegisterFontsForURL(url, .process, nil))
    precondition(CTFontManagerUnregisterFontsForURL(url, .process, nil))
    var error: Unmanaged<CFError>?
    precondition(!CTFontManagerUnregisterFontsForURL(url, .process, &error))
    guard let failure = error?.takeRetainedValue() as? NSError else { preconditionFailure("no error") }
    precondition(failure.domain == kCTFontManagerErrorDomain as String)
    precondition(failure.code == CTFontManagerError.notRegistered.rawValue && failure.code == 201)
    precondition(failure.userInfo[kCTFontManagerErrorFontURLsKey as String] as? [URL] == [url])
}
// Draws a line at (0, 40) on white and answers the RGB of every pixel that is not white, with its column.
func inkOfLine(_ text: NSAttributedString) -> [(x: Int, r: UInt8, g: UInt8, b: UInt8)] {
    let context = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
    context.textPosition = CGPoint(x: 0, y: 40)
    CTLineDraw(CTLineCreateWithAttributedString(text), context)
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    var ink: [(x: Int, r: UInt8, g: UInt8, b: UInt8)] = []
    for row in 0..<256 {
        for x in 0..<256 {
            let at = row * context.bytesPerRow + x * 4
            if bytes[at] != 255 || bytes[at + 1] != 255 || bytes[at + 2] != 255 {
                ink.append((x, bytes[at], bytes[at + 1], bytes[at + 2]))
            }
        }
    }
    return ink
}
// Color ranges follow characters that take more UTF-8 bytes than UTF-16 units, and a fallback
// face draws what the system font's own lacks.
func testDrawingColors() {
    let url = URL(fileURLWithPath: CommandLine.arguments[2])
    _ = CTFontManagerRegisterFontsForURL(url, .process, nil)
    let font = CTFontCreateWithName("BIZUDGothic-Regular", 128, nil)
    precondition(CTFontCopyPostScriptName(font) == "BIZUDGothic-Regular")
    let system = CTFontCreateWithName("MissingFont", 128, nil)
    for (string, font) in [("\u{3042}\u{3044}", font), ("\u{3042}\u{3044}", system)] {
        let text = NSMutableAttributedString(string: string, attributes: [NSAttributedString.Key(kCTFontAttributeName): font])
        text.addAttribute(NSAttributedString.Key(kCTForegroundColorAttributeName as String),
            value: CGColor(red: 1, green: 0, blue: 0, alpha: 1), range: NSRange(location: 0, length: 1))
        let ink = inkOfLine(text)
        let first = ink.filter { $0.x < 128 }, second = ink.filter { $0.x >= 128 }
        precondition(!first.isEmpty && first.allSatisfy { $0.r > $0.g && $0.r > $0.b }, "first glyph is not red")
        precondition(!second.isEmpty && second.allSatisfy { $0.r == $0.g && $0.g == $0.b }, "second glyph is not black")
    }
}
// What the closed probe set of docs/spec/CoreText/Truncation.md leaves open.
func testUnrecordedCut(_ mode: String, _ font: CTFont) {
    func line(_ text: String, _ font: CTFont) -> CTLine {
        CTLineCreateWithAttributedString(
            NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName): font]))
    }
    func width(_ line: CTLine) -> Double { CTLineGetTypographicBounds(line, nil, nil, nil) }
    let token = line("\u{2026}", font)
    switch mode {
    case "squeezeKana":
        precondition(CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: CommandLine.arguments[2]), .process, nil))
        let kana = line("\u{3042}\u{3044}\u{3046}", CTFontCreateWithName("BIZUDGothic-Regular", 20, nil))
        _ = CTLineCreateJustifiedLine(kana, 1, width(kana) - 4)
    case "cutComposed":
        let text = line("abq\u{301}cd", font)
        _ = CTLineCreateTruncatedLine(text, width(text) - 1, .start, nil)
    case "squeezeComposedKana", "cutComposedBehindJoined":
        precondition(CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: CommandLine.arguments[2]), .process, nil))
        let biz = CTFontCreateWithName("BIZUDGothic-Regular", 20, nil)
        if mode == "squeezeComposedKana" {
            let kana = line("\u{65E5}\u{304B}\u{3099}\u{672C}", biz)
            _ = CTLineCreateJustifiedLine(kana, 1, width(kana) - 4)
        } else {
            // The cut goes through the joined tone letters, so the composed q stands behind what is left of them.
            _ = CTLineCreateTruncatedLine(line("xy\u{2E5}\u{2E9}q\u{301}w", biz),
                width(line("q\u{301}w", biz)) + 0.5, .start, nil)
        }
    case "cutEmSpace":
        _ = CTLineCreateTruncatedLine(line("abc\u{2003}defghijklmnop", font), 61, .end, token)
    case "cutSpaceRun":
        _ = CTLineCreateTruncatedLine(line("abc   defghijklmnop", font), 106, .middle, token)
    case "justifiedOffsets":
        let cut = CTLineCreateTruncatedLine(line("abcdefghij", font), 60, .end, token)!
        let justified = CTLineCreateJustifiedLine(cut, 1, width(cut) + 30)!
        _ = CTLineGetOffsetForStringIndex(justified, 1, nil)
    case "justifiedStrippedCut":
        let spaced = line("Hello   ", font)
        let trimmed = CTLineCreateTruncatedLine(spaced,
            width(spaced) - CTLineGetTrailingWhitespaceWidth(spaced) + 1, .end, token)!
        let justified = CTLineCreateJustifiedLine(trimmed, 1, width(trimmed) + 30)!
        _ = CTLineCreateTruncatedLine(justified, 20, .end, token)
    default:
        preconditionFailure("unknown test mode")
    }
}
// A tabbed or truncated line draws as its runs do and moves the text position by its width
// (docs/spec/CoreText/Runs.md, U24).
func testComposedLineDrawing(_ mode: String, _ font: CTFont) {
    func line(_ text: String) -> CTLine {
        CTLineCreateWithAttributedString(
            NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName): font]))
    }
    let drawn: CTLine
    switch mode {
    case "drawTruncated": drawn = CTLineCreateTruncatedLine(line("abcdefghij"), 60, .end, line("\u{2026}"))!
    case "drawTab": drawn = line("A\tB")
    default: preconditionFailure("unknown test mode")
    }
    func picture(_ draw: (CGContext) -> Void) -> [UInt8] {
        let context = CGContext(data: nil, width: 128, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.textPosition = CGPoint(x: 0, y: 20)
        draw(context)
        return Array(UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self),
                                         count: context.bytesPerRow * context.height))
    }
    let whole = picture { context in
        CTLineDraw(drawn, context)
        precondition(context.textPosition == CGPoint(x: CTLineGetTypographicBounds(drawn, nil, nil, nil), y: 20))
    }
    let runs = CTLineGetGlyphRuns(drawn) as! [CTRun]
    let byRuns = picture { context in
        for run in runs { CTRunDraw(run, context, CFRangeMake(0, 0)) }
    }
    precondition(whole.contains { $0 != 0 }, "nothing drawn")
    // The line paints its glyphs at once and the runs one by one, so an edge may round one step apart.
    precondition(zip(whole, byRuns).allSatisfy { abs(Int($0) - Int($1)) <= 1 }, "the line and its runs draw differently")
}
func testUnsupported(_ mode: String) {
    let url = URL(fileURLWithPath: CommandLine.arguments[1])
    precondition(CTFontManagerRegisterFontsForURL(url, .process, nil))
    let font = CTFontCreateWithName("LiberationSans", 16, nil)
    let key = NSAttributedString.Key(kCTFontAttributeName)
    let attributed = NSMutableAttributedString(string: "AB", attributes: [key: font])
    switch mode {
    case "squeezeKana", "cutComposed", "cutEmSpace", "cutSpaceRun", "justifiedOffsets", "justifiedStrippedCut",
         "squeezeComposedKana", "cutComposedBehindJoined":
        testUnrecordedCut(mode, font)
    case "drawTruncated", "drawTab":
        testComposedLineDrawing(mode, font)
    case "matrixOffset", "matrixIndex", "matrixCarets", "matrixBounds", "matrixLanguageExtents":
        var stretch = CGAffineTransform(a: 2, b: 0, c: 0, d: 1.5, tx: 0, ty: 0)
        let stretched = CTFontCreateWithName("LiberationSans", 16, &stretch)
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: "AB", attributes: [key: stretched]))
        switch mode {
        case "matrixOffset": _ = CTLineGetOffsetForStringIndex(line, 1, nil)
        case "matrixIndex": _ = CTLineGetStringIndexForPosition(line, .zero)
        case "matrixCarets": CTLineEnumerateCaretOffsets(line) { _, _, _, _ in }
        case "matrixBounds": _ = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        default: _ = CTLineGetBoundsWithOptions(line, .includeLanguageExtents)
        }
    case "hangingUnrecorded", "rightToLeft":
        let text = mode == "hangingUnrecorded" ? "A\u{2212}" : "\u{5D0}\u{5D1}"
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [key: font]))
        if mode == "rightToLeft" {
            _ = CTLineGetOffsetForStringIndex(line, 1, nil)
        } else {
            _ = CTLineGetBoundsWithOptions(line, .useHangingPunctuation)
        }
    case "missingFont":
        // Text without a font takes Helvetica 12; a paragraph style is still refused.
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let bare = CTLineCreateWithAttributedString(NSAttributedString(string: "AB"))
        _ = CTLineGetTypographicBounds(bare, &ascent, &descent, &leading)
        precondition(ascent == 1577.0 * 12 / 2048 && descent == 471.0 * 12 / 2048 && leading == 0)
        _ = CTLineCreateWithAttributedString(NSAttributedString(
            string: "AB", attributes: [NSAttributedString.Key("NSParagraphStyle"): 1]))
    case "mixedFonts":
        attributed.addAttribute(key, value: CTFontCreateWithName("LiberationSans", 18, nil),
            range: NSRange(location: 1, length: 1))
        let frame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(attributed),
            CFRange(location: 0, length: 0), CGPath(rect: CGRect(x: 0, y: 0, width: 200, height: 100),
                                                    transform: nil), nil)
        let lines = CTFrameGetLines(frame) as! [CTLine]
        var ascent: CGFloat = 0
        precondition(lines.count == 1)
        _ = CTLineGetTypographicBounds(lines[0], &ascent, nil, nil)
        precondition(ascent == 1854.0 * 18 / 2048)
        attributed.addAttribute(NSAttributedString.Key("NSParagraphStyle"), value: 1,
            range: NSRange(location: 1, length: 1))
        _ = CTFramesetterCreateWithAttributedString(attributed)
    case "otherAttribute":
        let plain = CTLineGetTypographicBounds(CTLineCreateWithAttributedString(attributed), nil, nil, nil)
        attributed.addAttribute(NSAttributedString.Key("NSKern"), value: 1, range: NSRange(location: 1, length: 1))
        let kerned = CTLineCreateWithAttributedString(attributed)
        precondition(CTLineGetTypographicBounds(kerned, nil, nil, nil) == plain + 1)
        attributed.addAttribute(NSAttributedString.Key("CTLanguage"), value: "ja",
            range: NSRange(location: 1, length: 1))
        _ = CTLineCreateWithAttributedString(attributed)
    case "tabLine", "tabFrame":
        // Tabs with the system font are not recorded.
        let system = CTFontCreateWithName("NoSuchFont", 16, nil)
        precondition(CTFontCopyPostScriptName(system) == "Helvetica")
        let text = NSAttributedString(string: "A\tB", attributes: [key: system])
        if mode == "tabFrame" {
            _ = CTFramesetterCreateWithAttributedString(text)
        } else {
            _ = CTLineCreateWithAttributedString(text)
        }
    case "unmappedLine", "unmappedFrame", "narrowSpace":
        let bundledURL = URL(fileURLWithPath: CommandLine.arguments[2])
        precondition(CTFontManagerRegisterFontsForURL(bundledURL, .process, nil))
        let bundled = CTFontCreateWithName("BIZUDGothic-Regular", 20, nil)
        precondition(CTFontCopyPostScriptName(bundled) == "BIZUDGothic-Regular")
        let text = mode == "narrowSpace" ? "A\u{202F}B" : "A\u{1F600}B"
        let unsupported = NSAttributedString(string: text, attributes: [key: bundled])
        if mode == "unmappedFrame" {
            _ = CTFramesetterCreateWithAttributedString(unsupported)
        } else {
            _ = CTLineCreateWithAttributedString(unsupported)
        }
    case "frameAttributes":
        let setter = CTFramesetterCreateWithAttributedString(attributed)
        let ellipse = CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 100, height: 100), transform: nil)
        _ = CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), ellipse, NSDictionary() as CFDictionary)
    default:
        preconditionFailure("unknown test mode")
    }
}

if CommandLine.arguments.count == 4 {
    switch CommandLine.arguments[3] {
    case "systemRegular":
        _ = UIFont.systemFont(ofSize: 17)
    case "systemBold":
        _ = UIFont.boldSystemFont(ofSize: 17)
    case "systemFallback":
        _ = CTFontCreateWithName("MissingFont", 17, nil)
    case "unregisterTwice":
        testUnregisterTwice()
    default:
        testUnsupported(CommandLine.arguments[3])
    }
} else {
    testMeasurement()
    testPositionExtremes()
    testHangingMarks()
    testDrawingColors()
}
