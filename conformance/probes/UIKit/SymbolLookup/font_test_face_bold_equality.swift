// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_font_test_face_bold_equality(_ r: Recorder) {
    let face = "LiberationSans-Bold"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: face, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + face + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard let font = UIFont(name: face, size: 17) else { r.record("font", false); return }
    let c = UIImage.SymbolConfiguration(font: font)
    let weights: [UIImage.SymbolWeight] = [.unspecified, .regular, .medium, .semibold, .bold, .heavy]
    r.record("equals", weights.map { c == UIImage.SymbolConfiguration(pointSize: 17, weight: $0) })
}
