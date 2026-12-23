// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_sable_lighthouse_ledger(_ r: Recorder) {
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
    let fixture = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-fontreg-sable_lighthouse_ledger", isDirectory: true)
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

    var r_index = 0
    func words(_ scope: CTFontManagerScope, _ url: URL, _ unregister: Bool) {
        var error: Unmanaged<CFError>?
        let success = unregister ? CTFontManagerUnregisterFontsForURL(url as CFURL, scope, &error)
            : CTFontManagerRegisterFontsForURL(url as CFURL, scope, &error)
        r.record("success." + String(r_index), success)
        if let value = error?.takeRetainedValue() as? NSError {
            for (key, label) in [("NSLocalizedDescription", "description"), ("NSLocalizedFailureReason", "reason")] {
                let text = value.userInfo[key] as? String
                r.record(label + "." + String(r_index), text.map { full in full.split(separator: " ").map { $0.contains("/") ? "<path>" : String($0) }.joined(separator: " ") })
            }
            r.record("code." + String(r_index), value.code)
        }
        r_index += 1
    }
    words(.process, fixture.appendingPathComponent("strayed.ttf"), false)
    words(.process, write("scrap.ttf", [0x7b, 0x7d]), false)
    words(.process, bold, true)
    words(.persistent, bold, false)
    words(.process, bold, false)
    words(.process, bold, false)
    words(.process, copy(bold, "double.ttf"), false)
}
