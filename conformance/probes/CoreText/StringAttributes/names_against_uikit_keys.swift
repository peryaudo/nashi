// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import UIKit
import ProbeKit

func probe_CoreText_StringAttributes_names_against_uikit_keys(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
        var directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    let regular = "LiberationSans", bold = "LiberationSans-Bold", gothic = "BIZUDGothic-Regular"
    var registered: [URL] = []
    for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular"] {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    for name in [regular, bold, gothic] {
        let made = CTFontCreateWithName(name as CFString, 12, nil)
        if CTFontCopyPostScriptName(made) as String != name {
            r.record("testFontAvailable", false)
            return
        }
    }
    func font(_ name: String, _ size: CGFloat) -> CTFont { CTFontCreateWithName(name as CFString, size, nil) }
    r.record("kern", kCTKernAttributeName as String == NSAttributedString.Key.kern.rawValue)
    r.record("ligature", kCTLigatureAttributeName as String == NSAttributedString.Key.ligature.rawValue)
    r.record("tracking", kCTTrackingAttributeName as String == NSAttributedString.Key.tracking.rawValue)
    r.record("baselineOffset", kCTBaselineOffsetAttributeName as String == NSAttributedString.Key.baselineOffset.rawValue)
    r.record("strokeWidth", kCTStrokeWidthAttributeName as String == NSAttributedString.Key.strokeWidth.rawValue)
    r.record("strokeColor", kCTStrokeColorAttributeName as String == NSAttributedString.Key.strokeColor.rawValue)
    r.record("underlineStyle", kCTUnderlineStyleAttributeName as String == NSAttributedString.Key.underlineStyle.rawValue)
    r.record("underlineColor", kCTUnderlineColorAttributeName as String == NSAttributedString.Key.underlineColor.rawValue)
    r.record("foregroundColor", kCTForegroundColorAttributeName as String == NSAttributedString.Key.foregroundColor.rawValue)
    r.record("font", kCTFontAttributeName as String == NSAttributedString.Key.font.rawValue)
}
