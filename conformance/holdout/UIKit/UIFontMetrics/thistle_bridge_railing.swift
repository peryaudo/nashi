// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_thistle_bridge_railing(_ r: Recorder) {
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
    let categories: [(String, UIContentSizeCategory)] = [
        ("small", .small),
        ("medium", .medium),
        ("extraExtraLarge", .extraExtraLarge),
        ("accessibilityExtraLarge", .accessibilityExtraLarge),
        ("accessibilityExtraExtraLarge", .accessibilityExtraExtraLarge),
    ]
    let metrics = UIFontMetrics(forTextStyle: .title1)
    let sizes: [CGFloat] = [13.75, 28, 61]
    for (label, category) in categories {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        var fontSizes: [Double] = []
        for size in sizes {
            guard let base = UIFont(name: "LiberationSans", size: size) else {
                r.record("testFontAvailable", false)
                return
            }
            fontSizes.append(Double(metrics.scaledFont(for: base, compatibleWith: traits).pointSize))
        }
        r.record(label, fontSizes)
        r.record(label + "Values", sizes.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
    }
}
