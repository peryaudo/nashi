// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_hazel_compass_inkwell_parade(_ r: Recorder) {
    let testNames = ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"]
    let testFamilies = ["Liberation Sans", "BIZ UDGothic"]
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
    func registerTestFonts() -> Bool {
        for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
            guard let url = fontURL(file) else {
                r.record("testFontAvailable." + file, false)
                return false
            }
            if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
                registered.append(url)
            }
        }
        for name in ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
            let font = CTFontCreateWithName(name as CFString, 12, nil)
            guard CTFontCopyPostScriptName(font) as String == name else {
                r.record("testFontAvailable." + name, false)
                return false
            }
        }
        return true
    }
    guard registerTestFonts() else { return }
    func face(_ name: String, _ size: CGFloat) -> CTFont {
        return CTFontCreateWithName(name as CFString, size, nil)
    }
    let font = face("LiberationSans-Bold", 40)
    for (label, tag) in [("hhea", kCTFontTableHhea), ("post", kCTFontTablePost), ("vhea", kCTFontTableVhea)] {
        guard let data = CTFontCopyTable(font, CTFontTableTag(tag), []) else {
            r.record(label + ".nil", true)
            continue
        }
        let bytes = [UInt8](data as Data)
        r.record(label + ".length", bytes.count)
        r.record(label + ".checksum", bytes.reduce(UInt32(2166136261)) { ($0 ^ UInt32($1)) &* 16777619 })
    }
}
