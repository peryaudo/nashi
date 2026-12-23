// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_lookup_controls_and_invisibles(_ r: Recorder) {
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
    func lookup(_ font: CTFont, _ units: [UniChar], _ key: String) {
        var glyphs = Array(repeating: CGGlyph(0xFFFF), count: units.count)
        let result = CTFontGetGlyphsForCharacters(font, units, &glyphs, units.count)
        r.record(key + ".result", result)
        r.record(key + ".glyphs", glyphs)
    }
    if let regular = face("LiberationSans", 16) {
        for unit in [UniChar(0x9), 0xA, 0x200B, 0xAD, 0xA0, 0x20, 0x0, 0xB, 0xC, 0xD, 0x1F, 0x7F, 0x85] {
            lookup(regular, [unit], "regular." + String(unit))
        }
    }
    if let japanese = face("BIZUDGothic-Regular", 20) {
        for unit in [UniChar(0x9), 0xA, 0x200B, 0xAD, 0xA0, 0x20, 0x0, 0xB, 0xC, 0xD, 0x1F, 0x7F, 0x85] {
            lookup(japanese, [unit], "japanese." + String(unit))
        }
    }
}
