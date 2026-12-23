// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_copper_teapot_on_windowsill(_ r: Recorder) {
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
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    func face(_ name: String, _ size: CGFloat) -> CTFont? {
        let file = name == "LiberationSans" ? "LiberationSans-Regular" : name
        guard let url = fontURL(file) else {
            r.record("testFontAvailable." + name, false)
            return nil
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        let font = CTFontCreateWithName(name as CFString, size, nil)
        guard CTFontCopyPostScriptName(font) as String == name else {
            r.record("testFontAvailable." + name, false)
            return nil
        }
        return font
    }
    func names(_ font: CTFont, _ key: String) {
        let keys: [(String, CFString)] = [
            ("Copyright", kCTFontCopyrightNameKey),
            ("Family", kCTFontFamilyNameKey),
            ("SubFamily", kCTFontSubFamilyNameKey),
            ("Style", kCTFontStyleNameKey),
            ("Unique", kCTFontUniqueNameKey),
            ("Full", kCTFontFullNameKey),
            ("Version", kCTFontVersionNameKey),
            ("PostScript", kCTFontPostScriptNameKey),
            ("Trademark", kCTFontTrademarkNameKey),
            ("Manufacturer", kCTFontManufacturerNameKey),
            ("Designer", kCTFontDesignerNameKey),
            ("Description", kCTFontDescriptionNameKey),
            ("VendorURL", kCTFontVendorURLNameKey),
            ("DesignerURL", kCTFontDesignerURLNameKey),
            ("License", kCTFontLicenseNameKey),
            ("LicenseURL", kCTFontLicenseURLNameKey),
            ("SampleText", kCTFontSampleTextNameKey),
            ("PostScriptCID", kCTFontPostScriptCIDNameKey),
        ]
        for (label, nameKey) in keys {
            let value = CTFontCopyName(font, nameKey).map { $0 as String }
            r.record(key + "." + label, value)
            r.record(key + "." + label + ".present", value != nil)
        }
        r.record(key + ".postScript", CTFontCopyPostScriptName(font) as String)
        r.record(key + ".family", CTFontCopyFamilyName(font) as String)
    }
    if let font = face("BIZUDGothic-Bold", 20) {
        names(font, "heavy")
        r.record("heavy.shown", CTFontCopyDisplayName(font) as String)
        r.record("heavy.whole", CTFontCopyFullName(font) as String)
    }
}
