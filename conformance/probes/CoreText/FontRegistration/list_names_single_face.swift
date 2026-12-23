// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_list_names_single_face(_ r: Recorder) {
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
    func postScriptNames() -> [String] {
        ((CTFontManagerCopyAvailablePostScriptNames() as NSArray) as? [String]) ?? []
    }
    func familyNames() -> [String] {
        ((CTFontManagerCopyAvailableFontFamilyNames() as NSArray) as? [String]) ?? []
    }
    func occurrences(_ list: [String], _ name: String) -> Int {
        list.filter { $0 == name }.count
    }
    let regular = fontURL("LiberationSans-Regular")
    let bold = fontURL("LiberationSans-Bold")
    cleanup([regular, bold])
    defer { cleanup([regular, bold]) }

    func sample() -> (ps: [String], families: [String]) { (postScriptNames(), familyNames()) }
    let before = sample()
    r.record("registered", CTFontManagerRegisterFontsForURL(regular as CFURL, .process, nil))
    let during = sample()
    r.record("unregistered", CTFontManagerUnregisterFontsForURL(regular as CFURL, .process, nil))
    let after = sample()
    for (key, value) in [("before", before), ("during", during), ("after", after)] {
        r.record(key + ".regular", occurrences(value.ps, "LiberationSans"))
        r.record(key + ".bold", occurrences(value.ps, "LiberationSans-Bold"))
        r.record(key + ".family", occurrences(value.families, "Liberation Sans"))
    }
    r.record("psAdded", during.ps.count - before.ps.count)
    r.record("psRemaining", after.ps.count - before.ps.count)
    r.record("familiesAdded", during.families.count - before.families.count)
    r.record("familiesRemaining", after.families.count - before.families.count)
}
