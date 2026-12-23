// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_equality_across_positive_maximums(_ r: Recorder) {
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
    func capped(_ maximum: CGFloat, _ traits: UITraitCollection) -> UIFont {
        metrics.scaledFont(for: base, maximumPointSize: maximum, compatibleWith: traits)
    }
    compare("aboveBaseAtLarge", capped(20, large), capped(30, large))
    compare("aboveScaledAtLargest", capped(100, largest), capped(200, largest))
    compare("aboveScaledAgainstNone", capped(100, largest), metrics.scaledFont(for: base, compatibleWith: largest))
}
