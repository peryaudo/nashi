// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_font_point_sizes_by_style(_ r: Recorder) {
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
    let styles: [(String, UIFont.TextStyle)] = [
        ("largeTitle", .largeTitle),
        ("title1", .title1),
        ("title2", .title2),
        ("title3", .title3),
        ("headline", .headline),
        ("subheadline", .subheadline),
        ("body", .body),
        ("callout", .callout),
        ("footnote", .footnote),
        ("caption1", .caption1),
        ("caption2", .caption2),
        ("extraLargeTitle", .extraLargeTitle),
        ("extraLargeTitle2", .extraLargeTitle2),
    ]
    guard let base = UIFont(name: "BIZUDGothic-Regular", size: 17) else {
        r.record("testFontAvailable", false)
        return
    }
    let extraSmallTraits = UITraitCollection(preferredContentSizeCategory: .extraSmall)
    let accessibilityExtraExtraExtraLargeTraits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
    for (label, style) in styles {
        let metrics = UIFontMetrics(forTextStyle: style)
        r.record(label, [Double(metrics.scaledFont(for: base, compatibleWith: extraSmallTraits).pointSize), Double(metrics.scaledFont(for: base, compatibleWith: accessibilityExtraExtraExtraLargeTraits).pointSize)])
    }
}
