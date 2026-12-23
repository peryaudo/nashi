// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_equality_resolved_forms(_ r: Recorder) {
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
    let named = UIFontDescriptor(name: "BIZUDGothic-Regular", size: 18)
    let family = UIFontDescriptor(fontAttributes: [.family: "BIZ UDGothic", .size: 18])
    let ofFont = UIFont(descriptor: named, size: 0).fontDescriptor
    r.record("sameFont", UIFont(descriptor: named, size: 0) == UIFont(descriptor: family, size: 0))
    r.record("namedFamily", named == family)
    r.record("namedOfFont", named == ofFont)
    let plain = UIFont.systemFont(ofSize: 17).fontDescriptor
    let larger = UIFont.systemFont(ofSize: 20).fontDescriptor
    let body = UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body)
    let systemPairs: [(String, UIFontDescriptor, UIFontDescriptor)] = [
        ("systemTwice", UIFont.systemFont(ofSize: 17).fontDescriptor, plain),
        ("systemResized", plain.withSize(20), larger),
        ("systemResizedBack", plain.withSize(20).withSize(17), plain),
        ("systemOwnSize", plain.withSize(plain.pointSize), plain),
        ("systemAddedSize", plain.addingAttributes([.size: 20]), larger),
        ("systemAddedNothing", plain.addingAttributes([:]), plain),
        ("systemFromFontAtSize", UIFont(descriptor: plain, size: 20).fontDescriptor, larger),
        ("styleOwnSize", body.withSize(body.pointSize), body),
        ("styleTwice", UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body), body)]
    for (label, a, b) in systemPairs {
        r.record(label, a == b)
        if a == b { r.record(label + "SameHash", a.hash == b.hash) }
    }
}
