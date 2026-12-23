// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_design_system_weight(_ r: Recorder) {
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
    let base = UIFont.systemFont(ofSize: 23, weight: .semibold).fontDescriptor
    var results: [(String, UIFontDescriptor?)] = []
    for (label, design) in [("default", UIFontDescriptor.SystemDesign.default), ("rounded", .rounded),
                            ("monospaced", .monospaced), ("serif", .serif)] {
        let result = base.withDesign(design)
        results.append((label, result))
        r.record(label, result.map { system($0) })
        r.record(label + "EqualsReceiver", result.map { $0 == base })
    }
    for (i, first) in results.enumerated() {
        for second in results[(i + 1)...] {
            r.record(first.0 + "_" + second.0, first.1 != nil && first.1 == second.1)
        }
    }
    let boldBase = UIFont.boldSystemFont(ofSize: 23).fontDescriptor
    for (label, design) in [("default", UIFontDescriptor.SystemDesign.default), ("rounded", .rounded),
                            ("monospaced", .monospaced), ("serif", .serif)] {
        let result = boldBase.withDesign(design)
        r.record("boldSystem_" + label, result.map { system($0) })
        r.record("boldSystem_" + label + "EqualsReceiver", result.map { $0 == boldBase })
    }
}
