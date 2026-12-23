// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the Liberation Sans files, not registered with the system (ADR-0296).
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_registration_results(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs in a directory beneath the checkout and builds staged
        // copies of the sources, so the file is found from the working directory.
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
    let files = ["BIZUDGothic-Regular"]
    var registered: [URL] = []
    for file in files {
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
    func checkedFont(_ name: String, _ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == name
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    func attempt(_ url: URL, _ key: String) {
        var error: Unmanaged<CFError>?
        let success = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        r.record(key, [success, error != nil])
        if let error { _ = error.takeRetainedValue() }
        if success { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
    }
    let regular = fontURL("BIZUDGothic-Regular")
    attempt(regular, "registeredFile")
    attempt(regular.deletingLastPathComponent().appendingPathComponent("nashi-no-such-font.ttf"), "missingFile")
    let nonFont = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-line-measure-nonfont.txt")
    do {
        try Data([0x41, 0x42, 0x43]).write(to: nonFont)
        defer { try? FileManager.default.removeItem(at: nonFont) }
        attempt(nonFont, "nonFont")
    } catch { r.record("fixtureCreated", false) }
    let proportional = fontURL("LiberationSans-Regular")
    if FileManager.default.fileExists(atPath: proportional.path) { attempt(proportional, "newFile") }
    else { r.record("proportionalFileAvailable", false) }
}
