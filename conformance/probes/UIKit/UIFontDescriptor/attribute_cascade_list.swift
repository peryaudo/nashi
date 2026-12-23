// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_attribute_cascade_list(_ r: Recorder) {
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
    let next = UIFontDescriptor(name: "BIZUDGothic-Bold", size: 11)
    let descriptor = UIFontDescriptor(fontAttributes: [.name: "BIZUDGothic-Regular", .cascadeList: [next]])
    let list = descriptor.object(forKey: .cascadeList) as? [UIFontDescriptor]
    r.record("names", list?.map { safe($0.postscriptName) })
    r.record("sizes", list?.map { Double($0.pointSize) })
    r.record("font", face(UIFont(descriptor: descriptor, size: 14)))
    guard let liberationURL = fontURL("LiberationSans-Regular") else {
        r.record("listedFontAvailable", false)
        return
    }
    let liberationRegistered = CTFontManagerRegisterFontsForURL(liberationURL as CFURL, .process, nil)
    defer {
        if liberationRegistered {
            _ = CTFontManagerUnregisterFontsForURL(liberationURL as CFURL, .process, nil)
        }
    }
    guard let liberation = UIFont(name: "LiberationSans", size: 20), liberation.fontName == "LiberationSans" else {
        r.record("listedFontAvailable", false)
        return
    }
    let plain = UIFont(descriptor: UIFontDescriptor(name: "BIZUDGothic-Regular", size: 20), size: 0)
    let cascading = UIFont(descriptor: UIFontDescriptor(fontAttributes: [
        .name: "BIZUDGothic-Regular", .size: 20,
        .cascadeList: [UIFontDescriptor(name: "LiberationSans", size: 20)]]), size: 0)
    func width(_ text: String, _ font: UIFont) -> Double {
        return Double((text as NSString).size(withAttributes: [.font: font]).width)
    }
    // U+05D0 is in the listed face only; U+0E01 is in neither, so only its width against the plain font is kept.
    r.record("listedOnlyWidth", width("A\u{05D0}", cascading))
    r.record("listedOnlySameAsPlain", width("A\u{05D0}", cascading) == width("A\u{05D0}", plain))
    r.record("listedOnlyIsListedFace", width("\u{05D0}", cascading) == width("\u{05D0}", liberation))
    r.record("neitherSameAsPlain", width("A\u{0E01}", cascading) == width("A\u{0E01}", plain))
    r.record("coveredWidth", width("A", cascading))
    r.record("equalsPlain", cascading == plain)
    let kept = cascading.fontDescriptor.object(forKey: .cascadeList) as? [UIFontDescriptor]
    r.record("keptCount", kept?.count)
    r.record("keptListedName", kept?.first.map { $0.postscriptName == "LiberationSans" })
}
