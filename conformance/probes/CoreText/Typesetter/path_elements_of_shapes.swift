// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

// U26
func probe_CoreText_Typesetter_path_elements_of_shapes(_ r: Recorder) {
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
    func elements(_ key: String, _ path: CGPath) {
        var rows: [[Double]] = []
        var names: [String] = []
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint: names.append("move"); count = 1
            case .addLineToPoint: names.append("line"); count = 1
            case .addQuadCurveToPoint: names.append("quad"); count = 2
            case .addCurveToPoint: names.append("cubic"); count = 3
            case .closeSubpath: names.append("close"); count = 0
            @unknown default: names.append("unknown"); count = 0
            }
            var row: [Double] = []
            for index in 0..<count {
                row.append(Double(element.points[index].x))
                row.append(Double(element.points[index].y))
            }
            rows.append(row)
        }
        r.record(key + ".types", names)
        r.record(key + ".points", rows, as: .geometry)
    }
    let two = CGMutablePath()
    two.addRect(CGRect(x: 0, y: 0, width: 80, height: 40))
    two.addRect(CGRect(x: 100, y: 60, width: 80, height: 40))
    let cases: [(String, CGPath)] = [
        ("negative", rect(120, 80, -100, -60)),
        ("oval", CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 100, height: 80), transform: nil)),
        ("open", polygon([(0, 0), (100, 0), (100, 60)], closed: false)),
        ("two", two),
    ]
    for (name, path) in cases {
        elements(name, CTFrameGetPath(frame(framesetter("abc def"), path)))
    }
}
