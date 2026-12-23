// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_variant_symbolic_system_others(_ r: Recorder) {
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
    let base = UIFont.systemFont(ofSize: 19).fontDescriptor
    let cases: [(String, UIFontDescriptor.SymbolicTraits)] = [
        ("condensed", .traitCondensed), ("expanded", .traitExpanded), ("monoSpace", .traitMonoSpace),
        ("vertical", .traitVertical), ("optimized", .traitUIOptimized), ("serifClass", .classModernSerifs)]
    for (label, traits) in cases {
        let result = base.withSymbolicTraits(traits)
        r.record(label, result.map { system($0) })
        r.record(label + "EqualsReceiver", result.map { $0 == base })
    }
    let text = "Hamburgefons 0123" as NSString
    let baseFont = UIFont(descriptor: base, size: 0)
    let baseWidth = text.size(withAttributes: [.font: baseFont]).width
    for (label, traits) in cases {
        guard let result = base.withSymbolicTraits(traits) else { continue }
        let font = UIFont(descriptor: result, size: 0)
        r.record(label + "FontPointSize", Double(font.pointSize))
        r.record(label + "LineHeightChange", Double(font.lineHeight - baseFont.lineHeight))
        r.record(label + "LeadingChange", Double(font.leading - baseFont.leading))
        r.record(label + "SameWidth", text.size(withAttributes: [.font: font]).width == baseWidth)
        r.record(label + "FontEqualsBase", font == baseFont)
    }
}
