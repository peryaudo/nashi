// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_break_with_tracking(_ r: Recorder) {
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
    func key(_ name: CFString) -> NSAttributedString.Key { NSAttributedString.Key(name as String) }
    func text(_ string: String, _ face: CTFont?, _ extra: A = [:]) -> NSMutableAttributedString {
        var attributes = extra
        if let face { attributes[NSAttributedString.Key(kCTFontAttributeName as String)] = face }
        return NSMutableAttributedString(string: string, attributes: attributes)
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
    let face = font(regular, 16)
    let last = text("aaa bbb", face)
    last.addAttribute(key(kCTTrackingAttributeName), value: 10.0, range: NSRange(location: 6, length: 1))
    let every = text("aaa bbb ccc", face, [key(kCTTrackingAttributeName): 3.0])
    for width in [58, 62, 69, 80] {
        inspect("last" + String(width), framed(last, CGRect(x: 0, y: 0, width: CGFloat(width), height: 120)))
        inspect("every" + String(width), framed(every, CGRect(x: 0, y: 0, width: CGFloat(width), height: 120)))
    }
    suggest("suggested", every, 75)
    // A frame of exactly the size the framesetter suggests for the same string.
    func fitted(_ name: String, _ string: NSAttributedString, _ width: CGFloat) {
        let setter = CTFramesetterCreateWithAttributedString(string as CFAttributedString)
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, CFRangeMake(0, 0), nil,
                                                               CGSize(width: width, height: 10000), nil)
        r.record(name + ".size", [Double(size.width), Double(size.height)], as: .geometry)
        inspect(name, framed(string, CGRect(origin: .zero, size: size)))
    }
    let wide = text("aaa bbb", face, [key(kCTTrackingAttributeName): 10.0])
    fitted("oneLine", wide, 10000)
    fitted("oneLineLast", last, 10000)
    fitted("severalLines", every, 75)
    fitted("severalWide", text("aaa bbb ccc", face, [key(kCTTrackingAttributeName): 10.0]), 80)
    fitted("forced", text("aaa\nbbb", face, [key(kCTTrackingAttributeName): 10.0]), 10000)
}
