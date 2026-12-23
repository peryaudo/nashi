// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_mode_line_stroke(_ r: Recorder) {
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
    var registered: [URL] = []
    for file in ["LiberationSans-Regular"] {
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
    func checkedFont(_ size: CGFloat) -> CTFont? {
        let font = CTFontCreateWithName("LiberationSans" as CFString, size, nil)
        let matches = CTFontCopyPostScriptName(font) as String == "LiberationSans"
        if !matches { r.record("testFontAvailable", false) }
        return matches ? font : nil
    }
    // A 256 by 256 white bitmap; sample points are in its own coordinates, y upward from the bottom.
    func canvas() -> CGContext? {
        guard let context = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            r.record("context", false)
            return nil
        }
        context.saveGState()
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        context.restoreGState()
        return context
    }
    func sample(_ key: String, _ context: CGContext, _ points: [(Double, Double)]) {
        guard let data = context.data else { r.record(key + ".data", false); return }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let stride = context.bytesPerRow
        let values: [[Double]] = points.map { point in
            let offset = (255 - Int(point.1)) * stride + Int(point.0) * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(key, values, as: .sample)
    }
    func matrix(_ key: String, _ context: CGContext) {
        let m = context.textMatrix
        r.record(key, [Double(m.a), Double(m.b), Double(m.c), Double(m.d), Double(m.tx), Double(m.ty)], as: .geometry)
    }
    func position(_ key: String, _ context: CGContext) {
        r.record(key, context.textPosition, as: .geometry)
    }
    func line(_ text: String, _ font: CTFont, _ extra: [NSAttributedString.Key: Any] = [:]) -> CTLine {
        var attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        for (key, value) in extra { attributes[key] = value }
        return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes) as CFAttributedString)
    }
    guard let font = checkedFont(128), let context = canvas() else { return }
    context.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
    context.setStrokeColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    context.setLineWidth(4)
    context.setTextDrawingMode(.stroke)
    context.textPosition = CGPoint(x: 20, y: 30)
    CTLineDraw(line("I", font), context)
    sample("pixels", context, [(31, 70), (37, 70), (43, 70), (26, 70)])
    position("position", context)
    // The line width under a text matrix and under a font matrix that scale by 2.
    for name in ["textMatrix", "fontMatrix"] {
        guard checkedFont(64) != nil, let other = canvas() else { return }
        other.setStrokeColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
        other.setLineWidth(8)
        other.setTextDrawingMode(.stroke)
        var double = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 0, ty: 0)
        if name == "textMatrix" {
            guard let small = checkedFont(64) else { return }
            other.textMatrix = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 20, ty: 30)
            CTLineDraw(line("I", small), other)
        } else {
            other.textPosition = CGPoint(x: 20, y: 30)
            CTLineDraw(line("I", CTFontCreateWithName("LiberationSans" as CFString, 64, &double)), other)
        }
        sample(name + ".width", other, [(25, 70), (31, 70), (37, 70)])
    }
}
