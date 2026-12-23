// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the Liberation Sans files, not registered with the system (ADR-0296).
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_line_unregistered_file_kerning(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs in a directory beneath the checkout and builds staged
        // copies of the sources, so the file is found from the working directory.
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
    let url = fontURL("LiberationSans-Regular")
    let before = CTFontCreateWithName("LiberationSans" as CFString, 16, nil)
    r.record("availableBeforeRegistration", CTFontCopyPostScriptName(before) as String == "LiberationSans")
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
    }
    let font = CTFontCreateWithName("LiberationSans" as CFString, 16, nil)
    guard CTFontCopyPostScriptName(font) as String == "LiberationSans" else {
        r.record("testFontAvailable", false)
        return
    }
    let strings = ["AV", "To", "Population: 123,456,789"]
    for (index, string) in strings.enumerated() {
        let key = String(index)
        let text = NSAttributedString(string: string, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
        let line = CTLineCreateWithAttributedString(text)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(line)
        r.record(key + ".metrics", [Double(ascent), Double(descent), Double(leading)])
        r.record(key + ".glyphs", CTLineGetGlyphCount(line))
        r.record(key + ".measure", text: TextMeasurement(lines: [
            .init(location: range.location, length: range.length, width: width, height: Double(ascent + descent + leading))
        ], width: width, height: Double(ascent + descent + leading)))
    }
}
