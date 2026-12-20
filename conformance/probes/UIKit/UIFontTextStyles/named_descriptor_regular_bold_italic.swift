// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontTextStyles_named_descriptor_regular_bold_italic(_ r: Recorder) {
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
    let files = ["BIZUDGothic-Regular", "BIZUDGothic-Bold"]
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
    func checkedFont(_ name: String, _ size: CGFloat) -> UIFont? {
        guard let font = UIFont(name: name, size: size), font.fontName == name else {
            r.record("testFontAvailable", false)
            return nil
        }
        return font
    }
    guard let original = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let originalDescriptor = original.fontDescriptor
    r.record("originalTraits", originalDescriptor.symbolicTraits.rawValue)
    let requested: UIFontDescriptor.SymbolicTraits = [.traitBold, .traitItalic]
    guard let descriptor = originalDescriptor.withSymbolicTraits(requested) else {
        r.record("available", false)
        return
    }
    r.record("available", true)
    r.record("descriptorTraits", descriptor.symbolicTraits.rawValue)
    let font = UIFont(descriptor: descriptor, size: 0)
    r.record("face", font.fontName)
    r.record("resultTraits", font.fontDescriptor.symbolicTraits.rawValue)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight,
                         font.leading, font.capHeight, font.xHeight].map { Double($0) })
}
