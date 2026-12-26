// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import UIKit
import ProbeKit

func probe_CoreText_ParagraphStyles_uikit_paragraph_style_in_core_text(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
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
    for file in ["BIZUDGothic-Regular", "LiberationSans-Regular"] {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    func checkedFont(_ name: String, _ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == name
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    guard let biz = checkedFont("BIZUDGothic-Regular", 20),
          let sans = checkedFont("LiberationSans", 16) else { return }
    var storage: [() -> Void] = []
    defer { for release in storage { release() } }
    func setting<T>(_ spec: CTParagraphStyleSpecifier, _ value: T, size: Int? = nil) -> CTParagraphStyleSetting {
        let pointer = UnsafeMutablePointer<T>.allocate(capacity: 1)
        pointer.initialize(to: value)
        storage.append { pointer.deinitialize(count: 1); pointer.deallocate() }
        return CTParagraphStyleSetting(spec: spec, valueSize: size ?? MemoryLayout<T>.size, value: UnsafeRawPointer(pointer))
    }
    func style(_ settings: [CTParagraphStyleSetting]) -> CTParagraphStyle {
        settings.withUnsafeBufferPointer { CTParagraphStyleCreate($0.baseAddress, $0.count) }
    }
    func number(_ spec: CTParagraphStyleSpecifier, _ value: CGFloat) -> CTParagraphStyleSetting { setting(spec, value) }
    func align(_ value: CTTextAlignment) -> CTParagraphStyleSetting { setting(.alignment, value) }
    func wrap(_ value: CTLineBreakMode) -> CTParagraphStyleSetting { setting(.lineBreakMode, value) }
    func direction(_ value: CTWritingDirection) -> CTParagraphStyleSetting { setting(.baseWritingDirection, value) }
    func tab(_ alignment: CTTextAlignment, _ location: Double, _ options: CFDictionary? = nil) -> CTTextTab {
        CTTextTabCreate(alignment, location, options)
    }
    func tabs(_ list: [CTTextTab]) -> CTParagraphStyleSetting { setting(.tabStops, list as CFArray) }
    func attributed(_ text: String, _ style: CTParagraphStyle?, _ font: CTFont) -> NSMutableAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        if let style { attributes[NSAttributedString.Key(kCTParagraphStyleAttributeName as String)] = style }
        return NSMutableAttributedString(string: text, attributes: attributes)
    }
    func inspectLines(_ key: String, _ lines: [CTLine]) {
        var ranges: [[Int]] = []
        var widths: [Double] = []
        var trailing: [Double] = []
        var metrics: [[Double]] = []
        var glyphs: [Int] = []
        var offsets: [[Double]] = []
        for line in lines {
            var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
            widths.append(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
            metrics.append([Double(ascent), Double(descent), Double(leading)])
            let range = CTLineGetStringRange(line)
            ranges.append([range.location, range.length])
            trailing.append(CTLineGetTrailingWhitespaceWidth(line))
            glyphs.append(CTLineGetGlyphCount(line))
            offsets.append((range.location...(range.location + max(0, range.length))).map {
                Double(CTLineGetOffsetForStringIndex(line, $0, nil))
            })
        }
        r.record(key + ".ranges", ranges)
        r.record(key + ".widths", widths, as: .geometry)
        r.record(key + ".trailing", trailing, as: .geometry)
        r.record(key + ".metrics", metrics, as: .geometry)
        r.record(key + ".glyphs", glyphs)
        r.record(key + ".offsets", offsets, as: .geometry)
    }
    func inspect(_ key: String, _ string: CFAttributedString, _ width: CGFloat, _ height: CGFloat = 600, from location: Int = 0) {
        let setter = CTFramesetterCreateWithAttributedString(string)
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: height), transform: nil)
        let frame = CTFramesetterCreateFrame(setter, CFRangeMake(location, 0), path, nil)
        guard let lines = CTFrameGetLines(frame) as? [CTLine] else { r.record(key + ".cast", false); return }
        let whole = CTFrameGetStringRange(frame)
        let visible = CTFrameGetVisibleStringRange(frame)
        r.record(key + ".stringRange", [whole.location, whole.length])
        r.record(key + ".visibleRange", [visible.location, visible.length])
        r.record(key + ".count", lines.count)
        var origins = Array(repeating: CGPoint.zero, count: max(1, lines.count))
        if !lines.isEmpty {
            origins.withUnsafeMutableBufferPointer {
                CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), $0.baseAddress!)
            }
        }
        r.record(key + ".origins", origins.prefix(lines.count).map { [Double($0.x), Double($0.y)] }, as: .geometry)
        inspectLines(key, lines)
    }
    func suggest(_ key: String, _ string: CFAttributedString, _ width: CGFloat, _ height: CGFloat = 10000) {
        let setter = CTFramesetterCreateWithAttributedString(string)
        var fit = CFRange()
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, CFRangeMake(0, 0), nil, CGSize(width: width, height: height), &fit)
        r.record(key + ".size", [Double(size.width), Double(size.height)], as: .geometry)
        r.record(key + ".fit", [fit.location, fit.length])
    }
    func breaks(_ key: String, _ string: CFAttributedString, _ width: Double) {
        let typesetter = CTTypesetterCreateWithAttributedString(string)
        let length = (string as NSAttributedString).length
        for (name, cluster) in [("line", false), ("cluster", true)] {
            var start = 0
            var counts: [Int] = []
            while start < length && counts.count < 40 {
                let count = cluster
                    ? CTTypesetterSuggestClusterBreak(typesetter, start, width)
                    : CTTypesetterSuggestLineBreak(typesetter, start, width)
                counts.append(count)
                if count <= 0 { break }
                start += count
            }
            r.record(key + "." + name, counts)
        }
    }
    let native = NSMutableParagraphStyle()
    native.alignment = .right
    native.headIndent = 20
    native.firstLineHeadIndent = 30
    native.paragraphSpacing = 12
    let string = attributed("aaa bbb ccc\nddd", nil, biz)
    string.addAttribute(.paragraphStyle, value: native, range: NSRange(location: 0, length: string.length))
    inspect("uikit", string, 85)
    let other = attributed("aaa bbb ccc\nddd", nil, biz)
    other.addAttribute(.paragraphStyle, value: style([align(.center), number(.paragraphSpacing, 6)]), range: NSRange(location: 0, length: other.length))
    inspect("coreTextUnderUIKitKey", other, 85)
    for spacing: CGFloat in [8, 0.25] {
        let spaced = NSMutableParagraphStyle()
        spaced.lineSpacing = spacing
        let styled = attributed("Alpha beta gamma delta epsilon zeta\neta theta", nil, sans)
        styled.addAttribute(.paragraphStyle, value: spaced, range: NSRange(location: 0, length: styled.length))
        inspect("lineSpacing\(spacing)", styled, 90)
        suggest("lineSpacing\(spacing).suggested", styled, 90)
        for (name, spec) in [("adjustment", CTParagraphStyleSpecifier.lineSpacingAdjustment), ("minimum", .minimumLineSpacing)] {
            let own = attributed("Alpha beta gamma delta epsilon zeta\neta theta", style([number(spec, spacing)]), sans)
            inspect(name + "\(spacing)", own, 90)
            suggest(name + "\(spacing).suggested", own, 90)
        }
    }
}
