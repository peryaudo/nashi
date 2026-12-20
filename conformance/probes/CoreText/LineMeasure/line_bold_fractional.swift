// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_line_bold_fractional(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // ProbeHost runs in an empty directory beneath the checkout. The compiler
        // also stages probe sources, so neither location directly contains fonts.
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if manager.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        return nil
    }
    let files = ["BIZUDGothic-Bold"]
    var registered: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    for file in files {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        // Bundled or previously registered faces can reject repeat registration.
        let font = CTFontCreateWithName(file as CFString, 12, nil)
        guard CTFontCopyPostScriptName(font) as String == file else {
            r.record("testFontAvailable", false)
            return
        }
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
