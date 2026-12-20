// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_line_bold_fractional(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    let files = ["BIZUDGothic-Bold"]
    var registered: [URL] = []
    for file in files {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    func checkedFont(_ name: String, _ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == name
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    func attributed(_ text: String, _ font: CTFont) -> CFAttributedString {
        NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
    }
    func rangeValues(_ range: CFRange) -> [Int] { [range.location, range.length] }
    func measure(_ line: CTLine, _ key: String) {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(line)
        r.record(key + ".metrics", [Double(ascent), Double(descent), Double(leading)])
        r.record(key + ".trailing", CTLineGetTrailingWhitespaceWidth(line))
        r.record(key + ".glyphs", CTLineGetGlyphCount(line))
        r.record(key + ".measure", text: TextMeasurement(lines: [
            .init(location: range.location, length: range.length, width: width, height: Double(ascent + descent + leading))
        ], width: width, height: Double(ascent + descent + leading)))
    }
    for size: CGFloat in [12.25, 17.1, 20] {
        guard let font = checkedFont("BIZUDGothic-Bold", size) else { return }
        for (index, text) in ["AV", "office", "P A", "abc   "].enumerated() {
            measure(CTLineCreateWithAttributedString(attributed(text, font)), String(Double(size)) + "." + String(index))
        }
    }
}
