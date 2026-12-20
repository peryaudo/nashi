// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_stationery_face_comparison(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // ProbeHost runs in an empty directory beneath the checkout. The compiler
        // also stages probe sources, so neither location directly contains fonts.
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
    let files = ["BIZUDGothic-Regular", "BIZUDGothic-Bold"]
    var registered: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    for file in files {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        // Bundled or previously registered faces can reject repeat registration.
        let font = CTFontCreateWithName(file as CFString, 12, nil)
        guard CTFontCopyPostScriptName(font) as String == file else {
            r.record("testFontAvailable", false)
            return
        }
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
    guard let font = checkedFont("BIZUDGothic-Regular", 18),
          let same = checkedFont("BIZUDGothic-Regular", 18),
          let smaller = checkedFont("BIZUDGothic-Regular", 9),
          let bold = checkedFont("BIZUDGothic-Bold", 18) else { return }
    func compare<T: Hashable>(_ a: T, _ b: T, _ key: String) {
        r.record(key + ".equal", a == b)
        r.record(key + ".consistent", a != b || a.hashValue == b.hashValue)
        var first = Hasher(), second = Hasher()
        a.hash(into: &first)
        b.hash(into: &second)
        r.record(key + ".hashConsistent", a != b || first.finalize() == second.finalize())
    }
    compare(font, font, "font.self")
    compare(font, same, "font.same")
    compare(font, smaller, "font.smaller")
    compare(font, bold, "font.bold")
    let a = attributed("xyz", font), b = attributed("xyz", same), c = attributed("xyq", font)
    compare(a, a, "attributed.self")
    compare(a, b, "attributed.same")
    compare(a, c, "attributed.different")
    let line = CTLineCreateWithAttributedString(a), line2 = CTLineCreateWithAttributedString(b), line3 = CTLineCreateWithAttributedString(c)
    compare(line, line, "line.self")
    compare(line, line2, "line.same")
    compare(line, line3, "line.different")
    let setter = CTFramesetterCreateWithAttributedString(a), setter2 = CTFramesetterCreateWithAttributedString(b), setter3 = CTFramesetterCreateWithAttributedString(c)
    compare(setter, setter, "setter.self")
    compare(setter, setter2, "setter.same")
    compare(setter, setter3, "setter.different")
    let first = frame(setter, CFRangeMake(0, 0), 100, 100), second = frame(setter2, CFRangeMake(0, 0), 100, 100), third = frame(setter3, CFRangeMake(0, 0), 100, 100)
    compare(first, first, "frame.self")
    compare(first, second, "frame.same")
    compare(first, third, "frame.different")
    let array = CTFrameGetLines(first), array2 = CTFrameGetLines(second), array3 = CTFrameGetLines(third)
    compare(array, array, "array.self")
    compare(array, array2, "array.same")
    compare(array, array3, "array.different")
    let url = URL(fileURLWithPath: "test-font.ttf") as CFURL
    compare(url, url, "url.self")
    compare(url, URL(fileURLWithPath: "test-font.ttf") as CFURL, "url.same")
    compare(url, URL(fileURLWithPath: "other-font.ttf") as CFURL, "url.different")
}
