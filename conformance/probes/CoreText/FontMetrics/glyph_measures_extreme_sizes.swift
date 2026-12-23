// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_glyph_measures_extreme_sizes(_ r: Recorder) {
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
    if let tiny = face("LiberationSans", 0.001) {
        advances(tiny, [36], "tiny.advance")
        rects(tiny, [74], "tiny.rect")
    }
    if let half = face("LiberationSans", 0.5) {
        advances(half, [36], "half.advance")
        rects(half, [74], "half.rect")
    }
    if let fraction = face("LiberationSans", 17.3) {
        advances(fraction, [36], "fraction.advance")
        rects(fraction, [74], "fraction.rect")
    }
    if let thousand = face("LiberationSans", 1000) {
        advances(thousand, [36], "thousand.advance")
        rects(thousand, [74], "thousand.rect")
    }
    if let million = face("LiberationSans", 1000000) {
        advances(million, [36], "million.advance")
        rects(million, [74], "million.rect")
    }
}
