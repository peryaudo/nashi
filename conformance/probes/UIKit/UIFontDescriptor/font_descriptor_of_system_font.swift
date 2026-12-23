// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_font_descriptor_of_system_font(_ r: Recorder) {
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
    func system(_ descriptor: UIFontDescriptor) -> [String: Any] {
        return ["pointSize": Double(descriptor.pointSize), "symbolicTraits": Double(descriptor.symbolicTraits.rawValue)]
    }
    let fonts: [(String, UIFont)] = [
        ("plain", UIFont.systemFont(ofSize: 17)), ("bold", UIFont.boldSystemFont(ofSize: 21)),
        ("heavy", UIFont.systemFont(ofSize: 12, weight: .heavy)), ("preferred", UIFont.preferredFont(forTextStyle: .subheadline))]
    for (label, font) in fonts {
        let descriptor = font.fontDescriptor
        r.record(label, system(descriptor))
        r.record(label + "Rebuilt", UIFont(descriptor: descriptor, size: 0) == font)
    }
    if let italic = UIFont.systemFont(ofSize: 18).fontDescriptor.withSymbolicTraits(.traitItalic) {
        let font = UIFont(descriptor: italic, size: 0)
        r.record("italicByTraits", system(font.fontDescriptor))
        r.record("italicByTraitsRebuilt", UIFont(descriptor: font.fontDescriptor, size: 0) == font)
    }
}
