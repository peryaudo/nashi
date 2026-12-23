// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_no_font_frame_lines(_ r: Recorder) {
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
    typealias A = [NSAttributedString.Key: Any]
    func text(_ string: String, _ face: CTFont?, _ extra: A = [:]) -> NSMutableAttributedString {
        var attributes = extra
        if let face { attributes[NSAttributedString.Key(kCTFontAttributeName as String)] = face }
        return NSMutableAttributedString(string: string, attributes: attributes)
    }
    func line(_ string: NSAttributedString) -> CTLine {
        CTLineCreateWithAttributedString(string as CFAttributedString)
    }
    func measure(_ name: String, _ made: CTLine) {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(made, &ascent, &descent, &leading)
        let range = CTLineGetStringRange(made)
        r.record(name + ".metrics", [Double(ascent), Double(descent), Double(leading)], as: .geometry)
        r.record(name + ".trailing", Double(CTLineGetTrailingWhitespaceWidth(made)), as: .geometry)
        r.record(name + ".glyphs", CTLineGetGlyphCount(made))
        let height = Double(ascent + descent + leading)
        r.record(name + ".measure", text: TextMeasurement(lines: [
            .init(location: range.location, length: range.length, width: width, height: height)
        ], width: width, height: height))
    }
    func framed(_ string: NSAttributedString, _ rect: CGRect) -> CTFrame {
        let setter = CTFramesetterCreateWithAttributedString(string as CFAttributedString)
        return CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), CGPath(rect: rect, transform: nil), nil)
    }
    func inspect(_ name: String, _ made: CTFrame) {
        let visible = CTFrameGetVisibleStringRange(made)
        r.record(name + ".visible", [visible.location, visible.length])
        guard let lines = CTFrameGetLines(made) as? [CTLine], !lines.isEmpty else {
            r.record(name + ".count", 0)
            return
        }
        var origins = [CGPoint](repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(made, CFRangeMake(0, 0), &origins)
        r.record(name + ".origins", origins.map { [Double($0.x), Double($0.y)] }, as: .geometry)
        for (index, each) in lines.enumerated() { measure(name + ".line" + String(index), each) }
    }
    func suggest(_ name: String, _ string: NSAttributedString, _ width: CGFloat) {
        let setter = CTFramesetterCreateWithAttributedString(string as CFAttributedString)
        var fit = CFRangeMake(0, 0)
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, CFRangeMake(0, 0), nil,
                                                               CGSize(width: width, height: 10000), &fit)
        r.record(name + ".size", [Double(size.width), Double(size.height)], as: .geometry)
        r.record(name + ".fit", [fit.location, fit.length])
    }
    let made = framed(text("Hello\nAVATAR\noffice", nil), CGRect(x: 0, y: 0, width: 200, height: 100))
    inspect("frame", made)
    suggest("suggested", text("Hello\nAVATAR\noffice", nil), 200)
    let three = "Hello\nAVATAR\noffice"
    for size in [10, 14, 17, 24, 36, 100] {
        let named = text(three, CTFontCreateWithName("Helvetica" as CFString, CGFloat(size), nil))
        inspect("helvetica" + String(size), framed(named, CGRect(x: 0, y: 0, width: 1000, height: 1000)))
        suggest("helvetica" + String(size) + ".suggested", named, 1000)
    }
    let twelve = CTFontCreateWithName("Helvetica" as CFString, 12, nil)
    for word in ["float", "office"] {
        r.record(word + ".named.glyphs", CTLineGetGlyphCount(line(text(word, twelve))))
        r.record(word + ".absent.glyphs", CTLineGetGlyphCount(line(text(word, nil))))
    }
}
