// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_variant_family_on_system(_ r: Recorder) {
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
    func system(_ descriptor: UIFontDescriptor) -> [String: Any] {
        return ["pointSize": Double(descriptor.pointSize), "symbolicTraits": Double(descriptor.symbolicTraits.rawValue)]
    }
    let base = UIFont.systemFont(ofSize: 22, weight: .bold).fontDescriptor
    let changed = base.withFamily("BIZ UDGothic")
    r.record("result", system(changed))
    r.record("family", (changed.object(forKey: .family) as? String).map { safe($0) })
    r.record("font", face(UIFont(descriptor: changed, size: 0)))
    r.record("equalsReceiver", changed == base)
    let sources: [(String, UIFontDescriptor?)] = [
        ("weightBold", base),
        ("italic", UIFont.systemFont(ofSize: 22).fontDescriptor.withSymbolicTraits(.traitItalic)),
        ("body", UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body))]
    for (sourceLabel, optionalSource) in sources {
        guard let source = optionalSource else {
            r.record(sourceLabel + "SourceIsNil", true)
            continue
        }
        let routes: [(String, UIFontDescriptor)] = [
            ("Family", source.withFamily("BIZ UDGothic")),
            ("Added", source.addingAttributes([.family: "BIZ UDGothic"]))]
        for (routeLabel, routed) in routes {
            let label = sourceLabel + routeLabel
            let made = UIFont(descriptor: routed, size: 0)
            let size = made.pointSize
            r.record(label + "PointSize", Double(size))
            r.record(label + "FontTraits", made.fontDescriptor.symbolicTraits.rawValue)
            r.record(label + "EqualsSourceFont", made == UIFont(descriptor: source, size: 0))
            r.record(label + "EqualsSystem", made == UIFont.systemFont(ofSize: size))
            r.record(label + "EqualsBoldSystem", made == UIFont.boldSystemFont(ofSize: size))
            r.record(label + "EqualsTestRegular", made == UIFont(name: "BIZUDGothic-Regular", size: size))
            r.record(label + "EqualsTestBold", made == UIFont(name: "BIZUDGothic-Bold", size: size))
        }
    }
}
