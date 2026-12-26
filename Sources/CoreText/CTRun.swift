// SPDX-License-Identifier: Apache-2.0

// Glyph runs of a line: docs/spec/CoreText/Runs.md.
import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

/// A run owns its arrays, so that the pointers it answers live as long as it does.
public class CTRun: Hashable {
    internal let glyphs: UnsafeMutableBufferPointer<CGGlyph>
    internal let positions: UnsafeMutableBufferPointer<CGPoint>
    internal let indices: UnsafeMutableBufferPointer<CFIndex>
    internal let advances: [CGSize]
    internal let baseAdvances: [CGSize]
    internal let origins: [CGPoint]
    internal let faces: [FontFace]
    internal let paint: TextPaint
    internal let attributes: RunAttributes
    internal let range: CFRange
    internal let status: CTRunStatus
    /// The line that made the run, which the run does not keep.
    internal weak var line: CTLine?

    internal init(_ glyphs: [RunGlyph], positions: [CGPoint], advances: [CGSize], baseAdvances: [CGSize],
                  range: CFRange, status: CTRunStatus, line: CTLine) {
        self.glyphs = .allocate(capacity: glyphs.count)
        _ = self.glyphs.initialize(from: glyphs.map(\.glyph))
        self.positions = .allocate(capacity: glyphs.count)
        _ = self.positions.initialize(from: positions)
        indices = .allocate(capacity: glyphs.count)
        _ = indices.initialize(from: glyphs.map(\.index))
        self.advances = advances
        self.baseAdvances = baseAdvances
        origins = glyphs.map(\.offset)
        faces = glyphs.map(\.face)
        paint = glyphs[0].paint
        attributes = paint.source.served(by: glyphs[0].face)
        self.range = range
        self.status = status
        self.line = line
    }

    deinit {
        glyphs.deallocate()
        positions.deallocate()
        indices.deallocate()
    }

    internal var font: CTFont { paint.attributes.font }
    internal var count: Int { glyphs.count }

    /// The glyphs a range names: a length of 0 goes to the end of the run. What a range outside
    /// the run does is not recorded.
    internal func glyphRange(_ range: CFRange) -> Range<Int> {
        precondition(range.location >= 0 && range.location <= count && range.length >= 0
                     && range.length <= count - range.location, "CTRun: the range is outside the run")
        return range.location..<(range.length == 0 ? count : range.location + range.length)
    }

    public static func == (lhs: CTRun, rhs: CTRun) -> Bool {
        lhs.glyphs.elementsEqual(rhs.glyphs) && lhs.positions.elementsEqual(rhs.positions)
            && lhs.indices.elementsEqual(rhs.indices) && lhs.advances == rhs.advances
            && lhs.range.location == rhs.range.location && lhs.range.length == rhs.range.length
            && lhs.status == rhs.status && lhs.attributes == rhs.attributes
    }

    public func hash(into hasher: inout Hasher) {
        for glyph in glyphs { hasher.combine(glyph) }
        for index in indices { hasher.combine(index) }
        hasher.combine(range.location)
    }
}

@frozen public struct CTRunStatus: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static var rightToLeft: CTRunStatus { CTRunStatus(rawValue: 1) }
    public static var nonMonotonic: CTRunStatus { CTRunStatus(rawValue: 2) }
    public static var hasNonIdentityMatrix: CTRunStatus { CTRunStatus(rawValue: 4) }
}

public func CTLineGetGlyphRuns(_ line: CTLine) -> CFArray {
    line.glyphRuns(member: "CTLineGetGlyphRuns(_:)") as NSArray
}

public func CTRunGetTypeID() -> CFTypeID {
    UInt(bitPattern: ObjectIdentifier(CTRun.self))
}

public func CTRunGetGlyphCount(_ run: CTRun) -> CFIndex { run.count }

public func CTRunGetAttributes(_ run: CTRun) -> CFDictionary { run.attributes.values as NSDictionary }

public func CTRunGetStatus(_ run: CTRun) -> CTRunStatus { run.status }

public func CTRunGetGlyphsPtr(_ run: CTRun) -> UnsafePointer<CGGlyph>? {
    run.glyphs.baseAddress.map { UnsafePointer($0) }
}

public func CTRunGetGlyphs(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGGlyph>) {
    for (place, index) in run.glyphRange(range).enumerated() { buffer[place] = run.glyphs[index] }
}

public func CTRunGetPositionsPtr(_ run: CTRun) -> UnsafePointer<CGPoint>? {
    run.positions.baseAddress.map { UnsafePointer($0) }
}

public func CTRunGetPositions(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGPoint>) {
    for (place, index) in run.glyphRange(range).enumerated() { buffer[place] = run.positions[index] }
}

// The simulator answers no pointer to advances (docs/spec/CoreText/Runs.md U15).
public func CTRunGetAdvancesPtr(_ run: CTRun) -> UnsafePointer<CGSize>? { nil }

public func CTRunGetAdvances(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGSize>) {
    for (place, index) in run.glyphRange(range).enumerated() { buffer[place] = run.advances[index] }
}

public func CTRunGetStringIndicesPtr(_ run: CTRun) -> UnsafePointer<CFIndex>? {
    run.indices.baseAddress.map { UnsafePointer($0) }
}

public func CTRunGetStringIndices(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CFIndex>) {
    for (place, index) in run.glyphRange(range).enumerated() { buffer[place] = run.indices[index] }
}

public func CTRunGetStringRange(_ run: CTRun) -> CFRange { run.range }

public func CTRunGetTypographicBounds(
    _ run: CTRun, _ range: CFRange, _ ascent: UnsafeMutablePointer<CGFloat>?,
    _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?
) -> Double {
    let glyphs = run.glyphRange(range)
    // The metrics are those of the face that serves the run, wherever its baseline offset puts it.
    let font = run.font.served(by: run.faces[0])
    ascent?.pointee = CTFontGetAscent(font)
    descent?.pointee = CTFontGetDescent(font)
    leading?.pointee = CTFontGetLeading(font)
    return Double(glyphs.reduce(0) { $0 + run.advances[$1].width })
}

public func CTRunGetImageBounds(_ run: CTRun, _ context: CGContext?, _ range: CFRange) -> CGRect {
    let member = "CTRunGetImageBounds(_:_:_:)"
    let glyphs = run.glyphRange(range)
    // With a context, the line of the run has to be alive; without it the process ends.
    precondition(context == nil || run.line != nil, "CTRunGetImageBounds(_:_:_:): the run's line has been released")
    // Nor are the image bounds recorded for a font without a width or a height.
    guard !run.font.isFlat else { nashiUnimplemented("CTRunGetImageBounds(_:_:_:)") }
    let matrix = run.font.matrix
    // Where the font matrix takes a position; the context's text matrix has no part in it.
    func placed(_ index: Int) -> CGPoint {
        let position = run.positions[index]
        return CGPoint(x: matrix.a * position.x + matrix.c * position.y,
                       y: matrix.b * position.x + matrix.d * position.y)
    }
    let linear = CGAffineTransform(a: matrix.a, b: matrix.b, c: matrix.c, d: matrix.d, tx: 0, ty: 0)
    var bounds: CGRect?
    for index in glyphs where run.glyphs[index] != RunGlyph.deleted {
        let face = run.faces[index]
        let scale = run.font.size / CGFloat(face.units)
        let ink = face.inkBox(UInt32(run.glyphs[index]), member: member)
        guard ink.width != 0, ink.height != 0 else { continue }
        // The matrix takes the corners of the glyph's box, not its outline.
        let origin = placed(index)
        let box = CGRect(x: ink.x * scale, y: ink.y * scale, width: ink.width * scale, height: ink.height * scale)
            .applying(linear).offsetBy(dx: origin.x, dy: origin.y)
        bounds = bounds.map { $0.union(box) } ?? box
    }
    // The context moves the box to its text position and changes nothing else.
    let position = context?.textPosition ?? .zero
    let found = bounds ?? CGRect(origin: glyphs.first.map(placed) ?? .zero, size: .zero)
    return found.offsetBy(dx: position.x, dy: position.y)
}

public func CTRunGetBaseAdvancesAndOrigins(
    _ runRef: CTRun, _ range: CFRange, _ advancesBuffer: UnsafeMutablePointer<CGSize>?,
    _ originsBuffer: UnsafeMutablePointer<CGPoint>?
) {
    for (place, index) in runRef.glyphRange(range).enumerated() {
        advancesBuffer?[place] = runRef.baseAdvances[index]
        originsBuffer?[place] = runRef.origins[index]
    }
}

public func CTRunDraw(_ run: CTRun, _ context: CGContext, _ range: CFRange) {
    let member = "CTRunDraw(_:_:_:)"
    let matrix = context.textMatrix
    let glyphs = run.glyphRange(range)
    guard !run.font.isFlat, [matrix.a, matrix.b, matrix.c, matrix.d, matrix.tx, matrix.ty]
        .allSatisfy({ $0.isFinite }) else { nashiUnimplemented(member) }
    // Core Graphics is sent to a foreground color that is none, and the process ends.
    let asked = run.paint.attributes
    precondition(!(asked.foreground == .other && asked.hasCoreTextForeground),
                 "CTRunDraw(_:_:_:): the foreground color is not a CGColor")
    // Unlike a line, a run passes its positions through the text matrix. The font's matrix has no
    // part: the caller sets the run's as the text matrix.
    let upright = CTFont(face: run.font.face, size: run.font.size, matrix: .identity)
    let placed = glyphs.map { index in
        let position = run.positions[index]
        let move = CGAffineTransform(translationX: position.x, y: position.y).concatenating(matrix)
        return (origin: position.applying(matrix),
                commands: upright.outline(UInt32(run.glyphs[index]), of: run.faces[index], applying: move))
    }
    drawGlyphs([(RunPaint(asked, member: member), placed)], in: context)
}

public func CTRunGetTextMatrix(_ run: CTRun) -> CGAffineTransform {
    let matrix = run.font.matrix
    return CGAffineTransform(a: matrix.a, b: matrix.b, c: matrix.c, d: matrix.d, tx: 0, ty: 0)
}
