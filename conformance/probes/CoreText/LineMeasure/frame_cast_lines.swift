// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_frame_cast_lines(_ r: Recorder) {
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
    let files = ["BIZUDGothic-Regular"]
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
    func attributed(_ text: String, _ font: CTFont) -> CFAttributedString {
        NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
    }
    func rangeValues(_ range: CFRange) -> [Int] { [range.location, range.length] }
    func frame(_ setter: CTFramesetter, _ range: CFRange, _ width: CGFloat, _ height: CGFloat, _ x: CGFloat = 0, _ y: CGFloat = 0) -> CTFrame {
        CTFramesetterCreateFrame(setter, range, CGPath(rect: CGRect(x: x, y: y, width: width, height: height), transform: nil), nil)
    }
    guard let font = checkedFont("BIZUDGothic-Regular", 20) else { return }
    let setter = CTFramesetterCreateWithAttributedString(attributed("abc def ghi", font))
    let frame = frame(setter, CFRangeMake(0, 0), 30, 200)
    let array = CTFrameGetLines(frame)
    let forced = array as! [CTLine]
    let conditional = array as? [CTLine]
    r.record("forced", forced.map { rangeValues(CTLineGetStringRange($0)) })
    r.record("conditional", conditional?.map { rangeValues(CTLineGetStringRange($0)) })
}
