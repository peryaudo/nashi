// SPDX-License-Identifier: Apache-2.0

import CoreText
import CoreGraphics
import Foundation

// Expectations come from Liberation Sans design units and assumptions A1-A4
// in docs/spec/CoreText/LineMeasure.md. This is a target-only test.
func testMeasurement() {
    precondition(CTFontManagerScope(rawValue: UInt32.max)?.rawValue == UInt32.max)
    let scopes: [CTFontManagerScope] = [.none, .process, .persistent, .user]
    precondition(Set(scopes).count == 3)
    precondition(scopes.map { $0.rawValue } == [0, 1, 2, 2])
    precondition(scopes.allSatisfy { CTFontManagerScope(rawValue: $0.rawValue)?.hashValue == $0.hashValue })
    precondition(CommandLine.arguments.count == 3)
    var sourceDirectory = URL(fileURLWithPath: #filePath)
    for _ in 0..<3 { sourceDirectory.deleteLastPathComponent() }
    let bundledFont = sourceDirectory.appendingPathComponent("conformance/fonts/BIZUDGothic-Regular.ttf")
    precondition(bundledFont.path == CommandLine.arguments[2], bundledFont.path)
    precondition(FileManager.default.fileExists(atPath: bundledFont.path), bundledFont.path)
    precondition(CTFontManagerRegisterFontsForURL(bundledFont as CFURL, .process, nil))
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
    let url = URL(fileURLWithPath: CommandLine.arguments[1])
    precondition(CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil))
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
}
testMeasurement()
