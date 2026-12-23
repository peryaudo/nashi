// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_frame_draw_stroke_and_superscript(_ r: Recorder) {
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
    let blue = CGColor(red: 0.2, green: 0.3, blue: 0.9, alpha: 1)
    // A 256 by 256 white bitmap; points are in its own coordinates, y upward from the bottom.
    func canvas() -> CGContext {
        let context = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.saveGState()
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        context.restoreGState()
        return context
    }
    func pixel(_ context: CGContext, _ x: Int, _ y: Int) -> [Double] {
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (255 - y) * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    // Whether a pixel is at least half covered by a paint other than the white ground.
    func painted(_ context: CGContext, _ x: Int, _ y: Int) -> Bool {
        pixel(context, x, y).prefix(3).min()! < 0.5
    }
    func runs(_ count: Int, _ inside: (Int) -> Bool) -> [[Int]] {
        var found: [[Int]] = []
        var start: Int? = nil
        for index in 0...count {
            if index < count && inside(index) {
                if start == nil { start = index }
            } else if let first = start {
                found.append([first, index - 1])
                start = nil
            }
        }
        return found
    }
    // The painted stretches, first and last pixel, of one column from the bottom upward.
    func column(_ name: String, _ context: CGContext, _ x: Int) {
        r.record(name, runs(256) { painted(context, x, $0) })
    }
    func row(_ name: String, _ context: CGContext, _ y: Int) {
        r.record(name, runs(256) { painted(context, $0, y) })
    }
    func framed(_ string: NSAttributedString, _ rect: CGRect) -> CTFrame {
        let setter = CTFramesetterCreateWithAttributedString(string as CFAttributedString)
        return CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), CGPath(rect: rect, transform: nil), nil)
    }
    let made = text("I\nI", font(gothic, 64), [key(kCTStrokeWidthAttributeName): 4.0, key(kCTStrokeColorAttributeName): blue])
    made.addAttribute(key(kCTSuperscriptAttributeName), value: 1, range: NSRange(location: 2, length: 1))
    let context = canvas()
    CTFrameDraw(framed(made, CGRect(x: 20, y: 40, width: 180, height: 180)), context)
    column("column", context, 36)
    row("first", context, 190)
    row("second", context, 110)
}
