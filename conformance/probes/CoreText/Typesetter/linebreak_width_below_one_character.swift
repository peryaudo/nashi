// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

// U13
func probe_CoreText_Typesetter_linebreak_width_below_one_character(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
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
    var registered: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    for file in ["BIZUDGothic-Regular", "LiberationSans-Regular"] {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    func checkedFont(_ name: String, _ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == name
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    guard let biz = checkedFont("BIZUDGothic-Regular", 20),
          let sans = checkedFont("LiberationSans", 16) else { return }
    func attributed(_ text: String, _ font: CTFont) -> CFAttributedString {
        NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
    }
    func typesetter(_ text: String, _ font: CTFont) -> CTTypesetter {
        CTTypesetterCreateWithAttributedString(attributed(text, font))
    }
    let setter = typesetter("abc def", biz)
    r.record("five", CTTypesetterSuggestLineBreak(setter, 0, 5))
    r.record("fiveLater", CTTypesetterSuggestLineBreak(setter, 4, 5))
    // A forced break directly before a hard break, and the frame of the same width.
    for (name, text) in [("lf", "a\nb"), ("spaceLf", "a \nb"), ("spacesCrlf", "a  \r\nb"), ("lineSeparator", "a\u{2028}b"), ("secondLetter", "ab\nc")] {
        let broken = typesetter(text, biz)
        let length = text.utf16.count
        var start = 0
        var counts: [Int] = []
        while start < length && counts.count < 8 {
            let count = CTTypesetterSuggestLineBreak(broken, start, name == "secondLetter" ? 15 : 5)
            counts.append(count)
            if count <= 0 { break }
            start += count
        }
        r.record(name, counts)
        let area = CGPath(rect: CGRect(x: 0, y: 0, width: name == "secondLetter" ? 15 : 5, height: 200), transform: nil)
        let made = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(attributed(text, biz)), CFRangeMake(0, 0), area, nil)
        guard let lines = CTFrameGetLines(made) as? [CTLine] else { r.record(name + ".cast", false); return }
        r.record(name + ".frame", lines.map { line -> [Int] in
            let range = CTLineGetStringRange(line)
            return [range.location, range.length]
        })
    }
}
