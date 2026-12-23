// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_equality_with_negative_maximum(_ r: Recorder) {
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
    guard let base = UIFont(name: "BIZUDGothic-Regular", size: 17) else {
        r.record("testFontAvailable", false)
        return
    }
    func compare(_ label: String, _ x: UIFont, _ y: UIFont) {
        r.record(label + "Faces", [x.fontName, y.fontName])
        r.record(label + "PointSizes", [Double(x.pointSize), Double(y.pointSize)])
        r.record(label, [x == y, x.hash == y.hash, x === y])
    }
    let metrics = UIFontMetrics(forTextStyle: .body)
    let large = UITraitCollection(preferredContentSizeCategory: .large)
    let largest = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
    for (label, traits) in [("large", large), ("largest", largest)] {
        let uncapped = metrics.scaledFont(for: base, compatibleWith: traits)
        let minusOne = metrics.scaledFont(for: base, maximumPointSize: -1, compatibleWith: traits)
        let minusThirty = metrics.scaledFont(for: base, maximumPointSize: -30, compatibleWith: traits)
        compare(label + "AgainstNone", uncapped, minusOne)
        compare(label + "BetweenNegatives", minusOne, minusThirty)
    }
}
