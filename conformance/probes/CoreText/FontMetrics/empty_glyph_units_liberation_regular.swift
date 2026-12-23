// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_empty_glyph_units_liberation_regular(_ r: Recorder) {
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
    func rects(_ font: CTFont, _ glyphs: [CGGlyph], _ key: String, _ orientation: CTFontOrientation = .default) {
        var values = Array(repeating: CGRect(x: -7, y: -7, width: -7, height: -7), count: glyphs.count)
        let overall = CTFontGetBoundingRectsForGlyphs(font, orientation, glyphs, &values, glyphs.count)
        r.record(key + ".overall", overall)
        r.record(key + ".overallIsNull", overall.isNull)
        r.record(key + ".each", values)
        r.record(key + ".eachIsNull", values.map { $0.isNull })
    }
    if let font = face("LiberationSans", 2048) {
        let characters: [(String, UniChar)] = [
            ("space", 0x0020),
            ("noBreakSpace", 0x00A0),
            ("narrowNoBreakSpace", 0x202F),
            ("enSpace", 0x2002),
            ("emSpace", 0x2003),
        ]
        for (label, character) in characters {
            let units = [character]
            var glyphs: [CGGlyph] = [0xFFFF]
            r.record(label + ".found", CTFontGetGlyphsForCharacters(font, units, &glyphs, 1))
            r.record(label + ".glyph", glyphs[0])
            for (name, orientation) in [("default", CTFontOrientation.default), ("vertical", CTFontOrientation.vertical)] {
                var advance = [CGSize(width: -7, height: -7)]
                let sum = CTFontGetAdvancesForGlyphs(font, orientation, glyphs, &advance, 1)
                r.record(label + "." + name + "Advance.sum", sum)
                r.record(label + "." + name + "Advance.each", advance)
            }
            rects(font, glyphs, label + ".default", .default)
            rects(font, glyphs, label + ".vertical", .vertical)
        }
        rects(font, [171], "compositeOutline.vertical", .vertical)
        rects(font, [36, 98], "letterThenEmpty.vertical", .vertical)
        rects(font, [98, 36], "emptyThenLetter.vertical", .vertical)
        rects(font, [74, 98], "descenderThenEmpty.vertical", .vertical)
        rects(font, [98, 74], "emptyThenDescender.vertical", .vertical)
    }
}
