// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_attribute_fixed_advance(_ r: Recorder) {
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
    func number(_ value: Any) -> Double? {
        if let n = value as? Double { return n }
        if let n = value as? CGFloat { return Double(n) }
        if let n = value as? Int { return Double(n) }
        if let n = value as? UInt32 { return Double(n) }
        if let n = value as? UInt { return Double(n) }
        if let n = value as? NSNumber { return n.doubleValue }
        return nil
    }
    let base = UIFontDescriptor(name: "BIZUDGothic-Regular", size: 20)
    let fixed = base.addingAttributes([.fixedAdvance: 30])
    r.record("readBack", fixed.object(forKey: .fixedAdvance).flatMap { number($0) })
    for (label, descriptor) in [("plain", base), ("fixed", fixed)] {
        let font = UIFont(descriptor: descriptor, size: 0)
        r.record(label + "Width", Double(("iiWW" as NSString).size(withAttributes: [.font: font]).width))
    }
}
