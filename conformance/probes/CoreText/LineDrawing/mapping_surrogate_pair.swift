// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_mapping_surrogate_pair(_ r: Recorder) {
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
    for file in ["BIZUDGothic-Regular"] {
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
        let font = CTFontCreateWithName("BIZUDGothic-Regular" as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == "BIZUDGothic-Regular"
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    func map(_ key: String, _ text: String, _ font: CTFont) {
        let units = Array(text.utf16)
        var out = [CGGlyph](repeating: 777, count: units.count)
        let all = CTFontGetGlyphsForCharacters(font, units, &out, units.count)
        r.record(key + ".all", all)
        r.record(key + ".glyphs", out.map { Int($0) })
    }
    guard let font = checkedFont(20) else { return }
    map("mapped", "\u{2000B}", font)
    map("unmapped", "\u{1F600}I", font)
}
