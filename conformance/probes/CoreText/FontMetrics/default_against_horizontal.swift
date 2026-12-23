// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_default_against_horizontal(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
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
    func face(_ name: String, _ size: CGFloat) -> CTFont? {
        let file = name == "LiberationSans" ? "LiberationSans-Regular" : name
        guard let url = fontURL(file) else {
            r.record("testFontAvailable." + name, false)
            return nil
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        let font = CTFontCreateWithName(name as CFString, size, nil)
        guard CTFontCopyPostScriptName(font) as String == name else {
            r.record("testFontAvailable." + name, false)
            return nil
        }
        return font
    }
    func advances(_ font: CTFont, _ glyphs: [CGGlyph], _ key: String, _ orientation: CTFontOrientation = .default) {
        var values = Array(repeating: CGSize(width: -7, height: -7), count: glyphs.count)
        let sum = CTFontGetAdvancesForGlyphs(font, orientation, glyphs, &values, glyphs.count)
        r.record(key + ".sum", sum)
        r.record(key + ".each", values)
    }
    func rects(_ font: CTFont, _ glyphs: [CGGlyph], _ key: String, _ orientation: CTFontOrientation = .default) {
        var values = Array(repeating: CGRect(x: -7, y: -7, width: -7, height: -7), count: glyphs.count)
        let overall = CTFontGetBoundingRectsForGlyphs(font, orientation, glyphs, &values, glyphs.count)
        r.record(key + ".overall", overall)
        r.record(key + ".overallIsNull", overall.isNull)
        r.record(key + ".each", values)
        r.record(key + ".eachIsNull", values.map { $0.isNull })
    }
    if let regular = face("LiberationSans", 16) {
        advances(regular, [36, 74], "regular.defaultAdvance", .default)
        advances(regular, [36, 74], "regular.horizontalAdvance", .horizontal)
        rects(regular, [36, 74], "regular.defaultRect", .default)
        rects(regular, [36, 74], "regular.horizontalRect", .horizontal)
    }
    if let japanese = face("BIZUDGothic-Regular", 20) {
        advances(japanese, [36, 74], "japanese.defaultAdvance", .default)
        advances(japanese, [36, 74], "japanese.horizontalAdvance", .horizontal)
        rects(japanese, [36, 74], "japanese.defaultRect", .default)
        rects(japanese, [36, 74], "japanese.horizontalRect", .horizontal)
    }
}
