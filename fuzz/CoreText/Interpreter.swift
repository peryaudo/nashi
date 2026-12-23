// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import CoreText
import ProbeKit
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

private func refuseLines(_ reason: String) -> Never {
    fatalError("NashiFuzz: unusable input: \(reason)")
}

// The test fonts by PostScript name, each with its file in conformance/fonts.
private let fontFiles = [
    "LiberationSans": "LiberationSans-Regular", "LiberationSans-Bold": "LiberationSans-Bold",
    "BIZUDGothic-Regular": "BIZUDGothic-Regular", "BIZUDGothic-Bold": "BIZUDGothic-Bold",
]

private struct LineBatch: Decodable {
    struct Case: Decodable {
        let id: String
        let ops: [LineOperation]
    }
    let fuzz: Int
    let module: String
    let cases: [Case]
}

private struct LineOperation: Decodable {
    enum Name: String, Decodable {
        case font, append, width, metrics, line, carets, truncate, frame, suggest
    }
    let op: Name
    let name: String?
    let size: String?
    let text: String?
    let value: String?
    let type: Int?
    let token: String?
    let fraction: String?
    let height: String?
}

// The characters a piece of text may have. Others, among them tabs, supplementary and
// right-to-left characters and default-ignorable ones, are not measured (README).
private func allowed(_ scalar: Unicode.Scalar) -> Bool {
    switch scalar.value {
    case 0x0A, 0x0D, 0x20...0x7E, 0xA0...0xAC, 0xAE...0x17F, 0x300...0x36F, 0x2013...0x2026, 0x2028, 0x2029,
         0x3000...0x30FF, 0x4E00...0x9FFF, 0xFF01...0xFF5E: return true
    default: return false
    }
}

private func isMark(_ scalar: Unicode.Scalar) -> Bool {
    (0x300...0x36F).contains(scalar.value) || (0x3099...0x309A).contains(scalar.value)
}

private func number(_ text: String?, limit: Double) -> CGFloat {
    guard let text, let value = Double(text), value.isFinite, abs(value) <= limit else {
        refuseLines("expected a finite decimal of at most \(limit)")
    }
    return CGFloat(value)
}

private func checkPiece(_ text: String?, limit: Int) -> String {
    guard let text, text.utf16.count <= limit, text.unicodeScalars.allSatisfy(allowed) else {
        refuseLines("expected a short text of the measured characters")
    }
    // A mark stands on a letter of its own piece, so no cut of the operations leaves one alone.
    var previous: Unicode.Scalar?
    for scalar in text.unicodeScalars {
        if isMark(scalar), previous.map({ !$0.properties.isAlphabetic }) ?? true {
            refuseLines("a mark without its letter")
        }
        previous = scalar
    }
    return text
}

private func validate(_ operation: LineOperation) {
    switch operation.op {
    case .font:
        guard let name = operation.name, fontFiles[name] != nil else { refuseLines("unknown font") }
        _ = number(operation.size, limit: 1000)
    case .append: _ = checkPiece(operation.text, limit: 8)
    case .width: _ = number(operation.value, limit: 1e7)
    case .truncate:
        guard let type = operation.type, (0...2).contains(type) else { refuseLines("unknown truncation type") }
        _ = checkPiece(operation.token, limit: 4)
        _ = number(operation.fraction, limit: 4)
    case .frame, .suggest: _ = number(operation.height, limit: 1e7)
    case .metrics, .line, .carets: break
    }
}

private func fontFile(_ name: String) -> URL? {
    let manager = FileManager.default
    if let bundled = Bundle.main.url(forResource: name, withExtension: "ttf"),
       manager.fileExists(atPath: bundled.path) {
        return bundled
    }
    #if !canImport(Darwin)
    var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
    for _ in 0..<32 {
        let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
        if manager.fileExists(atPath: candidate.path) { return candidate }
        let parent = directory.deletingLastPathComponent()
        if parent.path == directory.path { break }
        directory = parent
    }
    #endif
    return nil
}

private struct State {
    var name = "BIZUDGothic-Regular"
    var size: CGFloat = 16
    var text = ""
    var width: CGFloat = 100

    var font: CTFont { CTFontCreateWithName(name as CFString, size, nil) }

    func attributed(_ string: String) -> CFAttributedString {
        NSAttributedString(string: string, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
            as CFAttributedString
    }

    func line(_ string: String) -> CTLine { CTLineCreateWithAttributedString(attributed(string)) }

    /// Whether the font has a glyph for every character but the line breaks. A case cut down by the
    /// minimizer may set a text in a font that lacks some of it.
    func covers(_ string: String) -> Bool {
        let units = string.unicodeScalars.filter { ![0x0A, 0x0D, 0x2028, 0x2029].contains($0.value) }
            .map { UniChar($0.value) }
        if units.isEmpty { return true }
        var glyphs = [CGGlyph](repeating: 0, count: units.count)
        return CTFontGetGlyphsForCharacters(font, units, &glyphs, units.count)
    }
}

/// Why a truncation is left out: what it would ask of the line is not recorded (README).
private func unrecorded(_ text: String, type: Int, token: String) -> String? {
    if type == 0 && token.isEmpty && text.contains(where: { $0.unicodeScalars.count > 1 && !$0.isNewline }) {
        return "composed character at a start cut without a token"
    }
    if type == 2 && !token.isEmpty {
        var blank = false
        for scalar in text.unicodeScalars {
            if blank && scalar.properties.isWhitespace { return "run of blanks at a middle cut" }
            blank = scalar.properties.isWhitespace
        }
        if blank { return "blank at the end at a middle cut" }
    }
    return nil
}

private func bounds(_ line: CTLine) -> [String: Any] {
    var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
    let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
    let range = CTLineGetStringRange(line)
    return [
        "range": [range.location, range.length], "width": width, "height": Double(ascent + descent + leading),
        "ascent": Double(ascent), "descent": Double(descent), "leading": Double(leading),
        "trailing": ["width": CTLineGetTrailingWhitespaceWidth(line)], "glyphs": CTLineGetGlyphCount(line),
    ]
}

private func carets(_ line: CTLine, length: Int) -> [String: Any] {
    let width = CTLineGetTypographicBounds(line, nil, nil, nil)
    var offsets: [[Double]] = []
    for index in 0...length {
        var secondary: CGFloat = 0
        let primary = CTLineGetOffsetForStringIndex(line, index, &secondary)
        offsets.append([Double(primary), Double(secondary)])
    }
    var calls: [[Any]] = []
    CTLineEnumerateCaretOffsets(line) { offset, index, isLeading, _ in calls.append([offset, index, isLeading]) }
    // Places that are unlikely to be the middle of a character.
    let indexes = [-0.1, 0.0137, 0.2371, 0.4983, 0.7519, 1.1].map {
        CTLineGetStringIndexForPosition(line, CGPoint(x: width * $0, y: 0))
    }
    return ["offsets": offsets, "calls": calls, "indexes": indexes]
}

private func truncation(_ state: State, _ operation: LineOperation) -> [String: Any] {
    let type = operation.type!, token = operation.token!
    guard state.covers(token) else { return ["skipped": "uncovered"] }
    if let reason = unrecorded(state.text, type: type, token: token) { return ["skipped": reason] }
    let source = state.line(state.text)
    let width = CTLineGetTypographicBounds(source, nil, nil, nil) * Double(number(operation.fraction, limit: 4))
    guard let line = CTLineCreateTruncatedLine(
        source, width, [CTLineTruncationType.start, .end, .middle][type],
        token.isEmpty ? nil : state.line(token)) else { return ["result": false] }
    return ["result": true, "bounds": bounds(line), "carets": carets(line, length: state.text.utf16.count)]
}

private func frame(_ state: State, height: CGFloat) -> [String: Any] {
    let setter = CTFramesetterCreateWithAttributedString(state.attributed(state.text))
    let path = CGPath(rect: CGRect(x: 0, y: 0, width: max(0, state.width), height: max(0, height)), transform: nil)
    let frame = CTFramesetterCreateFrame(setter, CFRangeMake(0, 0), path, nil)
    let lines = CTFrameGetLines(frame) as! [CTLine]
    var origins = [CGPoint](repeating: .zero, count: lines.count)
    if !lines.isEmpty { CTFrameGetLineOrigins(frame, CFRangeMake(0, 0), &origins) }
    let visible = CTFrameGetVisibleStringRange(frame)
    return [
        "lines": lines.enumerated().map { index, line in
            var measured = bounds(line)
            measured["origin"] = [Double(origins[index].x), Double(origins[index].y)]
            return measured
        },
        "visible": [visible.location, visible.length],
    ]
}

private func suggestion(_ state: State, height: CGFloat) -> [String: Any] {
    let setter = CTFramesetterCreateWithAttributedString(state.attributed(state.text))
    var fit = CFRangeMake(0, 0)
    let size = CTFramesetterSuggestFrameSizeWithConstraints(
        setter, CFRangeMake(0, 0), nil, CGSize(width: max(0, state.width), height: max(0, height)), &fit)
    return ["width": Double(size.width), "height": Double(size.height), "fit": [fit.location, fit.length]]
}

private func evaluate(_ operation: LineOperation, _ state: inout State) -> Any {
    switch operation.op {
    case .font:
        state.name = operation.name!
        state.size = number(operation.size, limit: 1000)
        return [CTFontCopyPostScriptName(state.font) as String, Double(CTFontGetSize(state.font))] as [Any]
    case .append:
        state.text += operation.text!
        return state.text.utf16.count
    case .width:
        state.width = number(operation.value, limit: 1e7)
        return Double(state.width)
    case .metrics:
        let font = state.font
        return ["ascent": Double(CTFontGetAscent(font)), "descent": Double(CTFontGetDescent(font)),
                "leading": Double(CTFontGetLeading(font)), "capHeight": Double(CTFontGetCapHeight(font)),
                "xHeight": Double(CTFontGetXHeight(font)), "unitsPerEm": Int(CTFontGetUnitsPerEm(font))] as [String: Any]
    case .line, .carets, .truncate, .frame, .suggest:
        guard state.covers(state.text) else { return ["skipped": "uncovered"] }
        switch operation.op {
        case .line: return bounds(state.line(state.text))
        case .carets: return carets(state.line(state.text), length: state.text.utf16.count)
        case .truncate: return truncation(state, operation)
        case .frame: return frame(state, height: number(operation.height, limit: 1e7))
        default: return suggestion(state, height: number(operation.height, limit: 1e7))
        }
    }
}

func probe_CoreText_Fuzz_Interpreter(_ recorder: Recorder) {
    guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"],
          let attributes = try? FileManager.default.attributesOfItem(atPath: path),
          attributes[.type] as? FileAttributeType == .typeRegular,
          let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
          let batch = try? JSONDecoder().decode(LineBatch.self, from: data),
          batch.fuzz == 1, batch.module == "CoreText" else {
        refuseLines("expected a CoreText format 1 batch in a regular file")
    }
    var ids = Set<String>()
    for item in batch.cases {
        let bytes = Array(item.id.utf8)
        guard (1...80).contains(bytes.count), bytes[0] != 46, bytes[0] != 45,
              bytes.allSatisfy({ (48...57).contains($0) || (65...90).contains($0) ||
                  (97...122).contains($0) || [45, 46, 95].contains($0) }),
              ids.insert(item.id).inserted else { refuseLines("invalid or duplicate case id") }
        item.ops.forEach(validate)
    }
    var registered: [URL] = []
    defer {
        for url in registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
    }
    for (name, file) in fontFiles.sorted(by: { $0.key < $1.key }) {
        guard let url = fontFile(file) else { refuseLines("no test font \(file)") }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) { registered.append(url) }
        guard CTFontCopyPostScriptName(CTFontCreateWithName(name as CFString, 12, nil)) as String == name else {
            refuseLines("the test font \(name) is not the one registered")
        }
    }
    recorder.record("fuzz", ["format": 1, "module": "CoreText", "cases": batch.cases.count])
    for item in batch.cases {
        let marker = "NashiFuzz: case \(item.id)\n".utf8CString
        let written = marker.withUnsafeBufferPointer { write(STDERR_FILENO, $0.baseAddress, $0.count - 1) }
        guard written == marker.count - 1 else { refuseLines("could not write case marker") }
        var state = State()
        recorder.record("case " + item.id, item.ops.map {
            ["op": $0.op.rawValue, "value": evaluate($0, &state)] as [String: Any]
        })
    }
}
