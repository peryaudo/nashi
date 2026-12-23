// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_unregister_through_symlink(_ r: Recorder) {
    // The oracle's app holds the test fonts in its bundle; the target finds them beneath the checkout.
    func fontURL(_ filename: String) -> URL {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if manager.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        r.record("testFontFileMissing." + filename, true)
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    func cleanup(_ urls: [URL]) {
        let scopes: [CTFontManagerScope] = [.none, .process, .persistent]
        for url in urls {
            for scope in scopes {
                var remaining = 3
                while remaining > 0 && CTFontManagerUnregisterFontsForURL(url as CFURL, scope, nil) { remaining -= 1 }
            }
        }
    }
    func found(_ name: String) -> Bool {
        CTFontCopyPostScriptName(CTFontCreateWithName(name as CFString, 16, nil)) as String == name
    }
    func describe(_ error: NSError) -> [String: Any] {
        var result: [String: Any] = [
            "domain": error.domain,
            "code": error.code,
            "keys": error.userInfo.keys.sorted()
        ]
        if let value = error.userInfo[kCTFontManagerErrorFontURLsKey as String] {
            if let elements = value as? [Any] {
                result["urls"] = elements.map { element -> String in
                    if let url = element as? URL { return url.lastPathComponent }
                    return "notURL"
                }
            } else {
                result["urls"] = "notArray"
            }
        }
        return result
    }
    func registerOne(_ url: URL, _ scope: CTFontManagerScope) -> [String: Any] {
        var error: Unmanaged<CFError>?
        let success = CTFontManagerRegisterFontsForURL(url as CFURL, scope, &error)
        var result: [String: Any] = ["success": success, "hasError": error != nil]
        if let error {
            if let value = error.takeRetainedValue() as? NSError { result["error"] = describe(value) }
        }
        return result
    }
    func unregisterOne(_ url: URL, _ scope: CTFontManagerScope) -> [String: Any] {
        var error: Unmanaged<CFError>?
        let success = CTFontManagerUnregisterFontsForURL(url as CFURL, scope, &error)
        var result: [String: Any] = ["success": success, "hasError": error != nil]
        if let error {
            if let value = error.takeRetainedValue() as? NSError { result["error"] = describe(value) }
        }
        return result
    }
    let fixture = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-fontreg-unregister_through_symlink", isDirectory: true)
    try? FileManager.default.removeItem(at: fixture)
    do {
        try FileManager.default.createDirectory(at: fixture, withIntermediateDirectories: true)
    } catch {
        r.record("fixtureCreated", false)
        return
    }
    defer { try? FileManager.default.removeItem(at: fixture) }
    func write(_ filename: String, _ bytes: [UInt8]) -> URL {
        let url = fixture.appendingPathComponent(filename)
        do { try Data(bytes).write(to: url) } catch { r.record("fixtureWritten", false) }
        return url
    }
    func copy(_ source: URL, _ filename: String) -> URL {
        let url = fixture.appendingPathComponent(filename)
        do { try FileManager.default.copyItem(at: source, to: url) } catch { r.record("fixtureCopied", false) }
        return url
    }
    let regular = fontURL("LiberationSans-Regular")
    let bold = fontURL("LiberationSans-Bold")
    cleanup([regular, bold])
    defer { cleanup([regular, bold]) }

    let original = copy(regular, "original.ttf")
    let link = fixture.appendingPathComponent("link.ttf")
    do { try FileManager.default.createSymbolicLink(at: link, withDestinationURL: original) }
    catch { r.record("linked", false) }
    defer { cleanup([link, original]) }
    r.record("register", registerOne(original, .process))
    r.record("unregisterLink", unregisterOne(link, .process))
    r.record("found", found("LiberationSans"))
    guard let dotted = URL(string: original.deletingLastPathComponent().absoluteString + "./original.ttf") else {
        r.record("dottedURL", false)
        return
    }
    defer { cleanup([dotted]) }
    r.record("dottedKept", dotted.path.contains("/./"))
    r.record("registerLink", registerOne(link, .process))
    r.record("registerDotted", registerOne(dotted, .process))
    r.record("unregisterDotted", unregisterOne(dotted, .process))
    r.record("foundAfterDotted", found("LiberationSans"))
}
