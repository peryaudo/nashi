// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_equality_same_construction(_ r: Recorder) {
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
    let pairs: [(String, UIFontDescriptor, UIFontDescriptor)] = [
        ("named", UIFontDescriptor(name: "BIZUDGothic-Regular", size: 18), UIFontDescriptor(name: "BIZUDGothic-Regular", size: 18)),
        ("dictionary", UIFontDescriptor(name: "BIZUDGothic-Regular", size: 18),
         UIFontDescriptor(fontAttributes: [.name: "BIZUDGothic-Regular", .size: 18])),
        ("added", UIFontDescriptor(name: "BIZUDGothic-Regular", size: 18),
         UIFontDescriptor(name: "BIZUDGothic-Regular", size: 18).addingAttributes([:]))]
    for (label, a, b) in pairs {
        r.record(label, a == b)
        r.record(label + "IsEqual", a.isEqual(b))
        if a == b { r.record(label + "SameHash", a.hash == b.hash) }
    }
}
