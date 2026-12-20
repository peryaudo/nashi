// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_font_name_matching(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    let files = ["BIZUDGothic-Regular", "BIZUDGothic-Bold"]
    var registered: [URL] = []
    for file in files {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    func checkedFont(_ name: String, _ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == name
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    let queries = ["BIZUDGothic-Regular", "BIZ UDGothic", "BIZ UDGothic Bold", "bizudgothic-regular", "BIZUDGothic-Bold"]
    guard checkedFont("BIZUDGothic-Regular", 20) != nil, checkedFont("BIZUDGothic-Bold", 20) != nil else { return }
    for query in queries {
        r.record(query, CTFontCopyPostScriptName(CTFontCreateWithName(query as CFString, 20, nil)) as String)
    }
    for query in ["", "NashiMissingTestFace"] {
        let name = CTFontCopyPostScriptName(CTFontCreateWithName(query as CFString, 20, nil)) as String
        r.record("fallback." + query, ["BIZUDGothic-Regular", "BIZUDGothic-Bold", "LiberationSans", "LiberationSans-Bold"].contains(name))
    }
}
