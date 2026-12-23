// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_hazel_pond_jetty(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // ProbeHost runs in an empty directory beneath the checkout.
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
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    for (file, name) in zip(["LiberationSans-Regular", "LiberationSans-Bold"], ["LiberationSans", "LiberationSans-Bold"]) {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        guard CTFontCopyPostScriptName(CTFontCreateWithName(name as CFString, 12, nil)) as String == name else {
            r.record("testFontAvailable", false)
            return
        }
    }
    func metricsOf(_ font: UIFont) -> [Double] {
        [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) }
    }
    guard let base = UIFont(name: "LiberationSans-Bold", size: 13.25) else {
        r.record("testFontAvailable", false)
        return
    }
    let metrics = UIFontMetrics(forTextStyle: .footnote)
    let plain = metrics.scaledFont(for: base)
    let large = metrics.scaledFont(for: base, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
    r.record("plain", metricsOf(plain))
    r.record("large", metricsOf(large))
    r.record("equal", plain == large)
    r.record("identicalBase", plain === base)
    r.record("equalsBase", plain == base)
}
