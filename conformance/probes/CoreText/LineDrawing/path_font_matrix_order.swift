// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_path_font_matrix_order(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
        var directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    var registered: [URL] = []
    for file in ["LiberationSans-Regular"] {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    func checkedFont(_ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName("LiberationSans" as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == "LiberationSans"
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    func glyphs(_ text: String, _ font: CTFont) -> [CGGlyph] {
        let units = Array(text.utf16)
        var out = [CGGlyph](repeating: 0, count: units.count)
        _ = CTFontGetGlyphsForCharacters(font, units, &out, units.count)
        return out
    }
    func elements(_ key: String, _ path: CGPath?) {
        guard let path else { r.record(key, nil as Int?); return }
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
    func box(_ key: String, _ path: CGPath?) {
        guard let path else { r.record(key, nil as Int?); return }
        r.record(key + ".empty", path.isEmpty)
        if !path.isEmpty { r.record(key, path.boundingBoxOfPath, as: .geometry) }
    }
    guard checkedFont(100) != nil else { return }
    var own = CGAffineTransform(a: 2, b: 0, c: 0, d: 1, tx: 10, ty: 5)
    let font = CTFontCreateWithName("LiberationSans" as CFString, 100, &own)
    var extra = CGAffineTransform(a: 1, b: 0, c: 0, d: 3, tx: 20, ty: 0)
    box("fontOnly", CTFontCreatePathForGlyph(font, glyphs("I", font)[0], nil))
    box("both", CTFontCreatePathForGlyph(font, glyphs("I", font)[0], &extra))
}
