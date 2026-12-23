// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_tangerine_grove_harvest_basket(_ r: Recorder) {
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
    if let font = face("LiberationSans-Bold", 19) {
        var glyphs: [CGGlyph] = [911, 912, 913]
        let units: [UniChar] = [0x6B, 0x6C, 0x6D]
        r.record("some", CTFontGetGlyphsForCharacters(font, units, &glyphs, 1))
        r.record("after", glyphs)
        r.record("none", CTFontGetGlyphsForCharacters(font, units, &glyphs, 0))
        r.record("still", glyphs)
    }
}
