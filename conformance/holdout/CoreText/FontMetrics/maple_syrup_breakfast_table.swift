// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_maple_syrup_breakfast_table(_ r: Recorder) {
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
    if let font = face("LiberationSans-Bold", 13.5) {
        var digits = [CGGlyph](repeating: 0, count: 4)
        let units: [UniChar] = Array("1470".utf16)
        r.record("found", CTFontGetGlyphsForCharacters(font, units, &digits, units.count))
        advances(font, digits, "digits")
        r.record("sumAlone", CTFontGetAdvancesForGlyphs(font, .horizontal, digits, nil, digits.count))
    }
}
