// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_attributes_family_weight(_ r: Recorder) {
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
    func safe(_ text: String) -> String {
        let inputs = ["", "Regular", "Bold", "regular", "bold", "NoSuchFace", "NoSuchFont-Regular", "NoSuch Family",
                      "Readable Name", "Another Label"]
        if text.lowercased().hasPrefix("biz") || inputs.contains(text) { return text }
        return "other"
    }
    func face(_ font: UIFont) -> [String: Any] {
        return ["fontName": safe(font.fontName), "pointSize": Double(font.pointSize)]
    }
    for (label, weight) in [("bold", UIFont.Weight.bold), ("light", .light), ("medium", .medium)] {
        let descriptor = UIFontDescriptor(fontAttributes: [
            .family: "BIZ UDGothic", .traits: [UIFontDescriptor.TraitKey.weight: weight.rawValue]])
        r.record(label, face(UIFont(descriptor: descriptor, size: 16)))
    }
    // A typed value is only read back from the dictionary: making a font of the descriptor, or comparing
    // it, ends the simulator's process.
    for (label, weight) in [("bold", UIFont.Weight.bold), ("light", .light), ("medium", .medium)] {
        let typed = UIFontDescriptor(fontAttributes: [
            .family: "BIZ UDGothic", .traits: [UIFontDescriptor.TraitKey.weight: weight]])
        let kept = typed.fontAttributes[.traits] as? [UIFontDescriptor.TraitKey: Any]
        r.record(label + "TypedKept", (kept?[.weight] as? UIFont.Weight) == weight)
    }
    let symbolic = UIFontDescriptor(fontAttributes: [
        .family: "BIZ UDGothic",
        .traits: [UIFontDescriptor.TraitKey.symbolic: UIFontDescriptor.SymbolicTraits.traitBold]])
    let kept = symbolic.fontAttributes[.traits] as? [UIFontDescriptor.TraitKey: Any]
    r.record("symbolicTypedKept", (kept?[.symbolic] as? UIFontDescriptor.SymbolicTraits) == .traitBold)
}
