// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_suggest_fractional_baselines(_ r: Recorder) {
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
    let files = ["BIZUDGothic-Regular"]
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
    func suggest(_ setter: CTFramesetter, _ range: CFRange, _ width: CGFloat, _ height: CGFloat, _ key: String) -> CGSize {
        var fit = CFRangeMake(-1, -1)
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, range, nil, CGSize(width: width, height: height), &fit)
        r.record(key + ".fit", rangeValues(fit))
        r.record(key + ".size", text: TextMeasurement(lines: [], width: Double(size.width), height: Double(size.height)))
        return size
    }
    for size: CGFloat in [14.4, 12.25, 17.1] {
        guard let font = checkedFont("BIZUDGothic-Regular", size) else { return }
        for count in [1, 2, 3] {
            let text = Array(repeating: "Ag", count: count).joined(separator: "\n")
            let setter = CTFramesetterCreateWithAttributedString(attributed(text, font))
            _ = suggest(setter, CFRangeMake(0, 0), 100, .greatestFiniteMagnitude, String(Double(size)) + "." + String(count))
        }
    }
}
