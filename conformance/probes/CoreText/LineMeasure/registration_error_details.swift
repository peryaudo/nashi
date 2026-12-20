// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_registration_error_details(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // ProbeHost runs in an empty directory beneath the checkout. The compiler
        // also stages probe sources, so neither location directly contains fonts.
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
    let files = ["BIZUDGothic-Regular"]
    var registered: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    for file in files {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        // Bundled or previously registered faces can reject repeat registration.
        let font = CTFontCreateWithName(file as CFString, 12, nil)
        guard CTFontCopyPostScriptName(font) as String == file else {
            r.record("testFontAvailable", false)
            return
        }
    }
    guard let regular = fontURL("BIZUDGothic-Regular") else { return }
    func attempt(_ url: URL, _ key: String) {
        var error: Unmanaged<CFError>?
        let success = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        r.record(key + ".success", success)
        r.record(key + ".hasError", error != nil)
        if let error {
            let value = error.takeRetainedValue()
            #if canImport(Darwin)
            r.record(key + ".domain", CFErrorGetDomain(value) as String)
            r.record(key + ".code", CFErrorGetCode(value))
            #else
            r.record(key + ".domain", value.domain)
            r.record(key + ".code", value.code)
            #endif
        }
        #if canImport(Darwin)
        if success { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    attempt(regular, "registeredFile")
    let manager = FileManager.default
    let fixture = manager.temporaryDirectory.appendingPathComponent("nashi-line-measure-registration-error", isDirectory: true)
    do {
        try manager.createDirectory(at: fixture, withIntermediateDirectories: false)
        defer { try? manager.removeItem(at: fixture) }
        attempt(fixture.appendingPathComponent("missing.ttf"), "missingFile")
        let nonFont = fixture.appendingPathComponent("nonfont.txt")
        try Data([0x41, 0x42, 0x43]).write(to: nonFont)
        attempt(nonFont, "nonFont")
    } catch {
        r.record("fixtureCreated", false)
    }
}
