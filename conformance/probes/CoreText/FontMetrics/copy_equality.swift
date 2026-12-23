// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_copy_equality(_ r: Recorder) {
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
    if let font = face("LiberationSans", 16) {
        let same = CTFontCreateCopyWithAttributes(font, 16, nil, nil)
        let zero = CTFontCreateCopyWithAttributes(font, 0, nil, nil)
        let bigger = CTFontCreateCopyWithAttributes(font, 32, nil, nil)
        let named = CTFontCreateWithName("LiberationSans" as CFString, 32, nil)
        r.record("sameEqualsOriginal", same == font)
        r.record("zeroEqualsOriginal", zero == font)
        r.record("biggerEqualsOriginal", bigger == font)
        r.record("biggerEqualsNamed", bigger == named)
        r.record("sameHashMatches", same.hashValue == font.hashValue)
        r.record("biggerHashMatchesNamed", bigger.hashValue == named.hashValue)
    }
}
