// SPDX-License-Identifier: Apache-2.0
// U+202F, which BIZUDGothic lacks: its advance and the face CoreText draws it with.
import Foundation
import CoreText
import ProbeKit

func probe_CoreText_Typesetter_fallback_narrow_no_break_space(_ r: Recorder) {
    let manager = FileManager.default
    let name = "BIZUDGothic-Regular"
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let found = url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(found as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(found as CFURL, .process, nil) }
        #endif
    }
    let biz = name
    guard CTFontCopyPostScriptName(CTFontCreateWithName(biz as CFString, 20, nil)) as String == biz else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    for size in [CGFloat(20), 40] {
        let font = CTFontCreateWithName(biz as CFString, size, nil)
        var character: [UniChar] = [0x202F]
        var glyph: [CGGlyph] = [0]
        let present = CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
        let string = NSAttributedString(string: "\u{202f}", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
        let line = CTLineCreateWithAttributedString(string as CFAttributedString)
        var names: [String] = []
        for run in CTLineGetGlyphRuns(line) as! [CTRun] {
            let attributes = CTRunGetAttributes(run) as NSDictionary
            let used = attributes[kCTFontAttributeName as String] as! CTFont
            names.append(CTFontCopyPostScriptName(used) as String)
        }
        let key = "narrowSpace" + String(Int(size))
        r.record(key + ".inFace", present)
        r.record(key + ".runFonts", names)
        r.record(key + ".advance", CTLineGetTypographicBounds(line, nil, nil, nil), as: .geometry)
    }
}
