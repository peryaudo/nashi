// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_suggested_frame_fit(_ r: Recorder) {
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
    func frame(_ setter: CTFramesetter, _ range: CFRange, _ width: CGFloat, _ height: CGFloat, _ x: CGFloat = 0, _ y: CGFloat = 0) -> CTFrame {
        CTFramesetterCreateFrame(setter, range, CGPath(rect: CGRect(x: x, y: y, width: width, height: height), transform: nil), nil)
    }
    func inspect(_ frame: CTFrame, _ key: String) {
        let array = CTFrameGetLines(frame)
        guard let lines = array as? [CTLine] else { r.record(key + ".cast", false); return }
        r.record(key + ".range", rangeValues(CTFrameGetStringRange(frame)))
        r.record(key + ".visible", rangeValues(CTFrameGetVisibleStringRange(frame)))
        var origins = Array(repeating: CGPoint.zero, count: max(1, lines.count))
        if !lines.isEmpty {
            origins.withUnsafeMutableBufferPointer {
                CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), $0.baseAddress!)
            }
        }
        r.record(key + ".origins", origins.prefix(lines.count).map { [Double($0.x), Double($0.y)] })
        var measured: [TextMeasurement.Line] = []
        for (index, line) in lines.enumerated() {
            var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
            let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
            let range = CTLineGetStringRange(line)
            measured.append(.init(location: range.location, length: range.length, width: width, height: Double(ascent + descent + leading)))
            r.record(key + ".metrics" + String(index), [Double(ascent), Double(descent), Double(leading)])
            r.record(key + ".trailing" + String(index), CTLineGetTrailingWhitespaceWidth(line))
            r.record(key + ".glyphs" + String(index), CTLineGetGlyphCount(line))
        }
        r.record(key + ".lines", text: TextMeasurement(lines: measured, width: measured.map { $0.width }.max() ?? 0, height: measured.reduce(0) { $0 + $1.height }))
    }
    func suggest(_ setter: CTFramesetter, _ range: CFRange, _ width: CGFloat, _ height: CGFloat, _ key: String) -> CGSize {
        var fit = CFRangeMake(-1, -1)
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, range, nil, CGSize(width: width, height: height), &fit)
        r.record(key + ".fit", rangeValues(fit))
        r.record(key + ".size", text: TextMeasurement(lines: [], width: Double(size.width), height: Double(size.height)))
        return size
    }
    guard let font = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let cases: [(String, CGFloat)] = [("aaa bbb ccc", 110), ("aaa bbb ccc", 70), ("aaa bbb ccc", 30), ("aaa\nbbb", 80), ("aaa\n\nbbb", 80), ("aaa\n", 80)]
    for (index, item) in cases.enumerated() {
        let setter = CTFramesetterCreateWithAttributedString(attributed(item.0, font))
        let key = String(index)
        let size = suggest(setter, CFRangeMake(0, 0), item.1, .greatestFiniteMagnitude, key)
        if size.width > 0 && size.height > 0 {
            inspect(frame(setter, CFRangeMake(0, 0), size.width, size.height), key + ".frame")
        }
    }
}
