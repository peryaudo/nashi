// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_font_point_sizes_by_category(_ r: Recorder) {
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
    for (file, name) in zip(["BIZUDGothic-Regular", "BIZUDGothic-Bold"], ["BIZUDGothic-Regular", "BIZUDGothic-Bold"]) {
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
        ("extraSmall", .extraSmall),
        ("small", .small),
        ("medium", .medium),
        ("large", .large),
        ("extraLarge", .extraLarge),
        ("extraExtraLarge", .extraExtraLarge),
        ("extraExtraExtraLarge", .extraExtraExtraLarge),
        ("accessibilityMedium", .accessibilityMedium),
        ("accessibilityLarge", .accessibilityLarge),
        ("accessibilityExtraLarge", .accessibilityExtraLarge),
        ("accessibilityExtraExtraLarge", .accessibilityExtraExtraLarge),
        ("accessibilityExtraExtraExtraLarge", .accessibilityExtraExtraExtraLarge),
    ]
    let metrics = UIFontMetrics(forTextStyle: .body)
    let sizes: [CGFloat] = [10.5, 17, 17.3, 100]
    for (label, category) in categories {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        var fontSizes: [Double] = []
        for size in sizes {
            guard let base = UIFont(name: "BIZUDGothic-Regular", size: size) else {
                r.record("testFontAvailable", false)
                return
            }
            fontSizes.append(Double(metrics.scaledFont(for: base, compatibleWith: traits).pointSize))
        }
        r.record(label, fontSizes)
        r.record(label + "Values", sizes.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
    }
}
