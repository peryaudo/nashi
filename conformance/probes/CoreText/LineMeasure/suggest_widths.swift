// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_suggest_widths(_ r: Recorder) {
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
    let files = ["BIZUDGothic-Regular"]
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
    func suggest(_ setter: CTFramesetter, _ range: CFRange, _ width: CGFloat, _ height: CGFloat, _ key: String) -> CGSize {
        var fit = CFRangeMake(-1, -1)
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, range, nil, CGSize(width: width, height: height), &fit)
        r.record(key + ".fit", rangeValues(fit))
        r.record(key + ".size", text: TextMeasurement(lines: [], width: Double(size.width), height: Double(size.height)))
        return size
    }
    guard let font = checkedFont("BIZUDGothic-Regular", 20) else { return }
    for width: CGFloat in [110, 109.5, 80, 70, 69.5, 40, 30, 29.5] {
        let setter = CTFramesetterCreateWithAttributedString(attributed("aaa bbb ccc", font))
        _ = suggest(setter, CFRangeMake(0, 0), width, .greatestFiniteMagnitude, String(Double(width)))
    }
    let setter = CTFramesetterCreateWithAttributedString(attributed("ab   ", font))
    _ = suggest(setter, CFRangeMake(0, 0), .greatestFiniteMagnitude, .greatestFiniteMagnitude, "trailing")
}
