// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_copy_with_new_sizes(_ r: Recorder) {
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
    func metrics(_ font: CTFont, _ key: String) {
        r.record(key + ".size", CTFontGetSize(font))
        r.record(key + ".unitsPerEm", CTFontGetUnitsPerEm(font))
        r.record(key + ".ascent", CTFontGetAscent(font))
        r.record(key + ".descent", CTFontGetDescent(font))
        r.record(key + ".leading", CTFontGetLeading(font))
        r.record(key + ".capHeight", CTFontGetCapHeight(font))
        r.record(key + ".xHeight", CTFontGetXHeight(font))
        r.record(key + ".box", CTFontGetBoundingBox(font))
        r.record(key + ".underlinePosition", CTFontGetUnderlinePosition(font))
        r.record(key + ".underlineThickness", CTFontGetUnderlineThickness(font))
        r.record(key + ".slant", CTFontGetSlantAngle(font))
    }
    func advances(_ font: CTFont, _ glyphs: [CGGlyph], _ key: String, _ orientation: CTFontOrientation = .default) {
        var values = Array(repeating: CGSize(width: -7, height: -7), count: glyphs.count)
        let sum = CTFontGetAdvancesForGlyphs(font, orientation, glyphs, &values, glyphs.count)
        r.record(key + ".sum", sum)
        r.record(key + ".each", values)
    }
    if let font = face("LiberationSans", 16) {
        do {
            let copy = CTFontCreateCopyWithAttributes(font, 16, nil, nil)
            r.record("same.postScript", CTFontCopyPostScriptName(copy) as String)
            metrics(copy, "same")
            advances(copy, [36], "same.advance")
        }
        do {
            let copy = CTFontCreateCopyWithAttributes(font, 32, nil, nil)
            r.record("double.postScript", CTFontCopyPostScriptName(copy) as String)
            metrics(copy, "double")
            advances(copy, [36], "double.advance")
        }
        do {
            let copy = CTFontCreateCopyWithAttributes(font, 12.5, nil, nil)
            r.record("fraction.postScript", CTFontCopyPostScriptName(copy) as String)
            metrics(copy, "fraction")
            advances(copy, [36], "fraction.advance")
        }
    }
}
