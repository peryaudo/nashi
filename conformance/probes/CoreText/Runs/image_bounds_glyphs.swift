// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the test font files, not registered with the system (ADR-0296).
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_image_bounds_glyphs(_ r: Recorder) {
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
    for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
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
    let regular = "LiberationSans", bold = "LiberationSans-Bold"
    let gothic = "BIZUDGothic-Regular", gothicBold = "BIZUDGothic-Bold"
    for name in [regular, bold, gothic, gothicBold] {
        let made = CTFontCreateWithName(name as CFString, 12, nil)
        if CTFontCopyPostScriptName(made) as String != name {
            r.record("testFontAvailable", false)
            return
        }
    }
    typealias A = [NSAttributedString.Key: Any]
    func font(_ name: String, _ size: CGFloat) -> CTFont { CTFontCreateWithName(name as CFString, size, nil) }
    func key(_ name: CFString) -> NSAttributedString.Key { NSAttributedString.Key(name as String) }
    let fontKey = key(kCTFontAttributeName)
    func text(_ string: String, _ face: CTFont?, _ extra: A = [:]) -> NSMutableAttributedString {
        var attributes = extra
        if let face { attributes[fontKey] = face }
        return NSMutableAttributedString(string: string, attributes: attributes)
    }
    func line(_ string: NSAttributedString) -> CTLine {
        CTLineCreateWithAttributedString(string as CFAttributedString)
    }
    func runs(_ made: CTLine) -> [CTRun] { CTLineGetGlyphRuns(made) as! [CTRun] }
    func attributes(_ run: CTRun) -> NSDictionary { CTRunGetAttributes(run) as NSDictionary }
    func keys(_ run: CTRun) -> [String] { attributes(run).allKeys.map { ($0 as? String) ?? String(describing: $0) }.sorted() }
    func face(_ run: CTRun) -> [String] {
        guard let value = attributes(run)[kCTFontAttributeName as String] else { return [] }
        let used = value as! CTFont
        return [CTFontCopyPostScriptName(used) as String, String(Double(CTFontGetSize(used)))]
    }
    func glyphs(_ run: CTRun) -> [Int] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CGGlyph](repeating: 0, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetGlyphs(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { Int($0) }
    }
    func positions(_ run: CTRun) -> [[Double]] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CGPoint](repeating: .zero, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetPositions(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { [Double($0.x), Double($0.y)] }
    }
    func advances(_ run: CTRun) -> [[Double]] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CGSize](repeating: .zero, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetAdvances(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { [Double($0.width), Double($0.height)] }
    }
    func indices(_ run: CTRun) -> [Int] {
        let count = CTRunGetGlyphCount(run)
        if count == 0 { return [] }
        var buffer = [CFIndex](repeating: 0, count: count)
        buffer.withUnsafeMutableBufferPointer { CTRunGetStringIndices(run, CFRangeMake(0, 0), $0.baseAddress!) }
        return buffer.map { Int($0) }
    }
    func stringRange(_ run: CTRun) -> [Int] {
        let range = CTRunGetStringRange(run)
        return [Int(range.location), Int(range.length)]
    }
    func status(_ run: CTRun) -> Int { Int(CTRunGetStatus(run).rawValue) }
    // Width, ascent, descent and leading of a range of glyphs; the zero range is the whole run.
    func bounds(_ run: CTRun, _ location: Int = 0, _ length: Int = 0) -> [Double] {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTRunGetTypographicBounds(run, CFRangeMake(location, length), &ascent, &descent, &leading)
        return [width, Double(ascent), Double(descent), Double(leading)]
    }
    func structure(_ name: String, _ made: CTLine) {
        let all = runs(made)
        r.record(name + ".runCount", all.count)
        r.record(name + ".lineGlyphs", CTLineGetGlyphCount(made))
        for (i, run) in all.prefix(16).enumerated() {
            let prefix = name + ".run" + String(i)
            r.record(prefix + ".count", CTRunGetGlyphCount(run))
            r.record(prefix + ".range", stringRange(run))
            r.record(prefix + ".indices", indices(run))
            r.record(prefix + ".status", status(run))
            r.record(prefix + ".keys", keys(run))
        }
    }
    func places(_ name: String, _ made: CTLine) {
        for (i, run) in runs(made).prefix(16).enumerated() {
            let prefix = name + ".run" + String(i)
            r.record(prefix + ".positions", positions(run), as: .geometry)
            r.record(prefix + ".advances", advances(run), as: .geometry)
            r.record(prefix + ".bounds", bounds(run), as: .geometry)
        }
    }
    func dump(_ name: String, _ made: CTLine) {
        structure(name, made)
        places(name, made)
        for (i, run) in runs(made).prefix(16).enumerated() {
            let prefix = name + ".run" + String(i)
            r.record(prefix + ".glyphs", glyphs(run))
            r.record(prefix + ".font", face(run))
        }
    }
    // The null rectangle has no finite numbers to record.
    func rect(_ name: String, _ value: CGRect) {
        r.record(name + ".null", value.isNull)
        let numbers = [value.origin.x, value.origin.y, value.size.width, value.size.height].map { Double($0) }
        if numbers.allSatisfy({ $0.isFinite }) { r.record(name, numbers) }
    }
    func bitmap() -> CGContext? {
        let made = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                             space: CGColorSpaceCreateDeviceRGB(),
                             bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        if made == nil { r.record("context", false) }
        return made
    }

    guard let context = bitmap() else { return }
    let plain = font(regular, 100)
    for (name, string) in [("h", "H"), ("ag", "Ag"), ("space", " "), ("word", "plow")] {
        let made = line(text(string, plain))
        for (i, run) in runs(made).enumerated() {
            let prefix = name + ".run" + String(i)
            rect(prefix + ".whole", CTRunGetImageBounds(run, context, CFRangeMake(0, 0)))
            if CTRunGetGlyphCount(run) >= 3 {
                rect(prefix + ".middle", CTRunGetImageBounds(run, context, CFRangeMake(1, 2)))
                rect(prefix + ".fromTwo", CTRunGetImageBounds(run, context, CFRangeMake(2, 0)))
            }
            rect(prefix + ".noContext", CTRunGetImageBounds(run, nil, CFRangeMake(0, 0)))
        }
    }
    // Fonts with a matrix, under the identity text matrix and under the run's own.
    let matrices: [(String, CGAffineTransform)] = [
        ("scale", CGAffineTransform(a: 2, b: 0, c: 0, d: 1.5, tx: 0, ty: 0)),
        ("shear", CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0)),
    ]
    for (name, matrix) in matrices {
        var copy = matrix
        let made = line(text("Hg", CTFontCreateWithName(regular as CFString, 100, &copy)))
        for (i, run) in runs(made).enumerated() {
            let prefix = name + ".run" + String(i)
            context.textMatrix = .identity
            rect(prefix + ".identity", CTRunGetImageBounds(run, context, CFRangeMake(0, 0)))
            context.textMatrix = CTRunGetTextMatrix(run)
            rect(prefix + ".runMatrix", CTRunGetImageBounds(run, context, CFRangeMake(0, 0)))
            context.textMatrix = .identity
        }
    }
    // A blank run away from the line's origin.
    let blank = text("H ", plain)
    blank.addAttribute(key(kCTForegroundColorAttributeName), value: CGColor(red: 1, green: 0, blue: 0, alpha: 1),
                       range: NSRange(location: 1, length: 1))
    let parted = line(blank)
    let pieces = runs(parted)
    r.record("blankAway.runCount", pieces.count)
    if pieces.count == 2, let fresh = bitmap(), let moved = bitmap() {
        rect("blankAway.fresh", CTRunGetImageBounds(pieces[1], fresh, CFRangeMake(0, 0)))
        moved.textPosition = CGPoint(x: 30, y: 40)
        rect("blankAway.moved", CTRunGetImageBounds(pieces[1], moved, CFRangeMake(0, 0)))
    }
}
