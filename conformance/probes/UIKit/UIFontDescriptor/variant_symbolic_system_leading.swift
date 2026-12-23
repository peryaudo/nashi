// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_variant_symbolic_system_leading(_ r: Recorder) {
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
    let base = UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body)
    let plain = UIFont(descriptor: base, size: 0)
    for (label, traits) in [("tight", UIFontDescriptor.SymbolicTraits.traitTightLeading), ("loose", .traitLooseLeading)] {
        let result = base.withSymbolicTraits(traits)
        r.record(label, result.map { system($0) })
        r.record(label + "LeadingChange", result.map { Double(UIFont(descriptor: $0, size: 0).leading - plain.leading) })
        r.record(label + "LineHeightChange", result.map { Double(UIFont(descriptor: $0, size: 0).lineHeight - plain.lineHeight) })
    }
}
