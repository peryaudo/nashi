// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

// U30
func probe_CoreText_Typesetter_shape_diamond_and_oval(_ r: Recorder) {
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
    func inspect(_ frame: CTFrame, _ key: String) {
        guard let lines = CTFrameGetLines(frame) as? [CTLine] else { r.record(key + ".cast", false); return }
        let whole = CTFrameGetStringRange(frame)
        let visible = CTFrameGetVisibleStringRange(frame)
        r.record(key + ".stringRange", [whole.location, whole.length])
        r.record(key + ".visibleRange", [visible.location, visible.length])
        r.record(key + ".count", lines.count)
        var origins = Array(repeating: CGPoint.zero, count: max(1, lines.count))
        if !lines.isEmpty {
            origins.withUnsafeMutableBufferPointer {
                CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), $0.baseAddress!)
            }
        }
        r.record(key + ".origins", origins.prefix(lines.count).map { [Double($0.x), Double($0.y)] }, as: .geometry)
        var ranges: [[Int]] = []
        var trailing: [Double] = []
        var measured: [TextMeasurement.Line] = []
        for line in lines {
            var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
            let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
            let range = CTLineGetStringRange(line)
            ranges.append([range.location, range.length])
            trailing.append(CTLineGetTrailingWhitespaceWidth(line))
            measured.append(.init(location: range.location, length: range.length, width: width, height: Double(ascent + descent + leading)))
        }
        r.record(key + ".ranges", ranges)
        r.record(key + ".trailing", trailing, as: .geometry)
        r.record(key + ".lines", text: TextMeasurement(lines: measured, width: measured.map { $0.width }.max() ?? 0, height: measured.reduce(0) { $0 + $1.height }))
    }
    func words(_ count: Int) -> String {
        (0..<count).map { ["abc", "def", "ghi", "jkl", "mno"][$0 % 5] }.joined(separator: " ")
    }
    func framesetter(_ text: String) -> CTFramesetter {
        CTFramesetterCreateWithAttributedString(attributed(text, biz))
    }
    func frame(_ setter: CTFramesetter, _ path: CGPath, _ location: Int = 0) -> CTFrame {
        CTFramesetterCreateFrame(setter, CFRangeMake(location, 0), path, nil)
    }
    func shape(_ path: CGPath, _ text: String, _ key: String) {
        inspect(frame(framesetter(text), path), key)
    }
    func polygon(_ points: [(CGFloat, CGFloat)], closed: Bool = true) -> CGMutablePath {
        let path = CGMutablePath()
        for (index, point) in points.enumerated() {
            if index == 0 {
                path.move(to: CGPoint(x: point.0, y: point.1))
            } else {
                path.addLine(to: CGPoint(x: point.0, y: point.1))
            }
        }
        if closed { path.closeSubpath() }
        return path
    }
    func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGPath {
        CGPath(rect: CGRect(x: x, y: y, width: width, height: height), transform: nil)
    }
    let text = words(100)
    shape(polygon([(100, 0), (200, 100), (100, 200), (0, 100)]), text, "diamond")
    shape(CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 200, height: 160), transform: nil), text, "oval")
    shape(CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 120, height: 120), transform: nil), text, "circle")
    // One character per break, over growing circles: a row's length steps where its stretch gains 10 points.
    let solid = framesetter(String(repeating: "a", count: 200))
    for step in 0...40 {
        let side = 120 + CGFloat(step) * 0.25
        let made = frame(solid, CGPath(ellipseIn: CGRect(x: 0, y: 0, width: side, height: side), transform: nil))
        guard let lines = CTFrameGetLines(made) as? [CTLine] else { r.record("sweep.cast", false); return }
        r.record("sweep\(step)", lines.map { line -> [Int] in
            let range = CTLineGetStringRange(line)
            return [range.location, range.length]
        })
    }
}
