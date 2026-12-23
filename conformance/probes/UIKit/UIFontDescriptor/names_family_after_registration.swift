// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_names_family_after_registration(_ r: Recorder) {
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
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    for file in ["BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        guard CTFontCopyPostScriptName(CTFontCreateWithName(file as CFString, 12, nil)) as String == file else {
            r.record("testFontAvailable", false)
            return
        }
    }
    func count() -> Int { return UIFont.familyNames.filter { $0 == "BIZ UDGothic" }.count }
    r.record("after", count())
    // An earlier probe of this process may have left a face registered, so both are taken out.
    let urls = ["BIZUDGothic-Regular", "BIZUDGothic-Bold"].compactMap(fontURL)
    for url in urls {
        _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
    }
    registered = []
    r.record("unregistered", count())
    for url in urls where CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
        registered.append(url)
    }
    r.record("registeredAgain", count())
    for url in registered {
        _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
    }
    registered = []
    let remaining = UIFont.fontNames(forFamilyName: "BIZ UDGothic")
    r.record("namesUnregisteredCount", min(remaining.count, 9))
    r.record("namesUnregistered", remaining.prefix(8).map { $0.hasPrefix("BIZ") ? $0 : "other" })
}
