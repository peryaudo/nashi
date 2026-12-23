// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_willow_brook_crossing(_ r: Recorder) {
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
    let base = UIFontDescriptor(fontAttributes: [.family: "BIZ UDGothic", .face: "Regular", .size: 9])
    let list = base.matchingFontDescriptors(withMandatoryKeys: [.family, .face])
    r.record("count", min(list.count, 9))
    r.record("names", list.prefix(8).map { safe($0.postscriptName) })
    r.record("sizes", list.prefix(8).map { Double($0.pointSize) })
}
