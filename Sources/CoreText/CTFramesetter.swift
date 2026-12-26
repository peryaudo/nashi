// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime

public class CTFramesetter: Hashable {
    internal let typesetter: CTTypesetter
    /// The attributes of every UTF-16 unit of the text.
    internal let attributes: [LineAttributes]

    internal init(_ typesetter: CTTypesetter, member: String) {
        self.typesetter = typesetter
        attributes = lineStyle(typesetter.text, member: member).paints.map { $0.attributes }
        // Frames of a rotated or sheared font are not observed.
        guard attributes.allSatisfy({ $0.font.isUpright }) else { nashiUnimplemented(member) }
    }

    public static func == (lhs: CTFramesetter, rhs: CTFramesetter) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    private func range(_ requested: CFRange) -> CFRange {
        let count = typesetter.text.length
        precondition(requested.location >= 0 && requested.location <= count && requested.length >= 0)
        let length = requested.length == 0 ? count - requested.location : requested.length
        precondition(length <= count - requested.location)
        return CFRangeMake(requested.location, length)
    }

    /// The lines of a rectangle of `width` and `height`. `suggesting` breaks as the suggestion of
    /// a size does, which lets the last character's tracking hang beyond the width.
    internal func layout(_ requested: CFRange, width: CGFloat, height: CGFloat, path: CGPath,
                         suggesting: Bool = false, member: String) -> CTFrame {
        let range = range(requested)
        guard typesetter.font != nil, range.length > 0, width >= 0, height > 0 else {
            return CTFrame(range: range, lines: [], origins: [], path: path)
        }
        var lines: [CTLine] = []
        var origins: [CGPoint] = []
        var baselines: [CGFloat] = []
        var location = range.location
        let limit = range.location + range.length
        var above: FrameLine?
        var rightToLeftScript: Bool?
        var end = location
        var extent: CGFloat = 0
        while location < limit {
            let hang = suggesting ? attributes[location..<limit].compactMap { $0.tracking }.max() ?? 0 : 0
            let next = typesetter.frameLine(&location, limit: limit, width: width, hang: hang,
                                            rightToLeftScript: &rightToLeftScript, member: member)
            // Baselines stand apart by the rounded metrics of the two lines.
            var baseline = next.ascent
            if let above, let last = baselines.last { baseline = last + above.distance(to: next) }
            guard baseline + next.descent <= height else { break }
            above = next
            lines.append(next.line)
            baselines.append(baseline)
            origins.append(CGPoint(x: next.x, y: height - baseline))
            end = location
            extent = max(extent, next.margin + next.line.visibleWidth + max(0, -next.style.tailIndent))
        }
        let frame = CTFrame(range: range, lines: lines, origins: origins, path: path)
        frame.baselines = baselines
        frame.lastDescent = above?.descent ?? 0
        frame.extent = extent
        frame.visibleEnd = end
        return frame
    }

    /// The lines of any other path: each takes a band one line step high, from the top of the
    /// path's bounding box down, and a band may leave several stretches beside each other.
    internal func layout(_ requested: CFRange, shape path: CGPath, member: String) -> CTFrame {
        let range = range(requested)
        let bounds = path.boundingBox
        guard let font = typesetter.font, range.length > 0, !bounds.isNull else {
            return CTFrame(range: range, lines: [], origins: [], path: path)
        }
        // The bands of a shaped path are of one height, and no paragraph style is recorded in one.
        guard attributes.allSatisfy({
            $0.font == font && $0.baselineOffset == 0 && ($0.paragraph ?? .init()) == .init()
        }) else {
            nashiUnimplemented(member)
        }
        let shape = PathShape(path)
        let metrics = LineMetrics(font)
        // No answer covers a path without finite bounds, a font without a step, or more rows than
        // can be walked one by one.
        guard [bounds.minX, bounds.minY, bounds.width, bounds.height].allSatisfy({ $0.isFinite }),
              metrics.step > 0, bounds.height / metrics.step <= 100_000 else { nashiUnimplemented(member) }
        var lines: [CTLine] = []
        var origins: [CGPoint] = []
        var location = range.location
        let limit = range.location + range.length
        var row: CGFloat = 0
        while location < limit {
            let baseline = bounds.maxY - metrics.ascent - row * metrics.step
            let bottom = baseline - metrics.descent.rounded()
            // The band of the last row ends on the lowest point of the path, within rounding.
            guard bottom > bounds.minY - 0.5 else { break }
            for span in shape.spans(from: bottom, to: baseline + metrics.ascent) where location < limit {
                let next = line(&location, limit: limit, width: span.maxX - span.minX,
                                emptyBelowOne: true, member: member)
                lines.append(next.line)
                origins.append(CGPoint(x: span.minX - bounds.minX, y: baseline - bounds.minY))
                // What follows a hard break starts on the next row.
                if next.ends { break }
            }
            row += 1
        }
        return CTFrame(range: range, lines: lines, origins: origins, path: path)
    }

    /// The line that starts at `location`, which moves past it, and whether it ends in a hard
    /// break. A stretch of a shaped path too narrow for one character stays empty.
    private func line(_ location: inout Int, limit: Int, width: CGFloat, emptyBelowOne: Bool = false,
                      member: String) -> (line: CTLine, ends: Bool) {
        let start = location
        var count = typesetter.breakCount(from: start, limit: limit, width: Double(width), cluster: false,
                                          member: member)
        if emptyBelowOne {
            let first = NSMaxRange(typesetter.composedCharacter(at: start).range)
            let alone = typesetter.line(start..<min(first, limit), following: "", member: member)
            if alone.visibleWidth > width { count = 0 }
        }
        location += count
        let following = location < limit ? typesetter.composedCharacter(at: location).text : ""
        var line = typesetter.line(start..<location, following: following, member: member)
        // An empty line of a frame keeps its place in the string.
        if count == 0 { line = line.moved(to: start) }
        return (line, line.text.last?.isLineSeparator == true)
    }
}

private struct LineMetrics {
    let ascent: CGFloat
    let descent: CGFloat
    let step: CGFloat

    init(_ font: CTFont) {
        ascent = CTFontGetAscent(font).rounded()
        descent = CTFontGetDescent(font)
        step = ascent + descent.rounded() + CTFontGetLeading(font).rounded()
    }
}

public func CTFramesetterCreateWithAttributedString(_ attrString: CFAttributedString) -> CTFramesetter {
    let member = "CTFramesetterCreateWithAttributedString(_:)"
    return CTFramesetter(CTTypesetter(attrString, member: member), member: member)
}

public func CTFramesetterSuggestFrameSizeWithConstraints(
    _ framesetter: CTFramesetter, _ stringRange: CFRange, _ frameAttributes: CFDictionary?,
    _ constraints: CGSize, _ fitRange: UnsafeMutablePointer<CFRange>?
) -> CGSize {
    // Nor is the size suggested for a font with a matrix.
    guard frameAttributes == nil, framesetter.attributes.allSatisfy({ $0.font.hasIdentityMatrix }) else {
        nashiUnimplemented("CTFramesetterSuggestFrameSizeWithConstraints(_:_:_:_:_:)")
    }
    let frame = framesetter.layout(stringRange,
        width: constraints.width == 0 ? .greatestFiniteMagnitude : constraints.width,
        height: constraints.height == 0 ? .greatestFiniteMagnitude : constraints.height,
        path: CGPath(rect: .zero, transform: nil),
        suggesting: true, member: "CTFramesetterSuggestFrameSizeWithConstraints(_:_:_:_:_:)")
    fitRange?.pointee = frame.visible
    guard let baseline = frame.baselines.last else { return .zero }
    return CGSize(width: frame.extent, height: (baseline + frame.lastDescent).rounded(.up))
}

public func CTFramesetterCreateFrame(
    _ framesetter: CTFramesetter, _ stringRange: CFRange, _ path: CGPath, _ frameAttributes: CFDictionary?
) -> CTFrame {
    let member = "CTFramesetterCreateFrame(_:_:_:_:)"
    guard frameAttributes == nil else { nashiUnimplemented(member) }
    let bounds = path.boundingBox
    let frame = PathShape.isRectangle(path)
        ? framesetter.layout(stringRange, width: bounds.width, height: bounds.height, path: path, member: member)
        : framesetter.layout(stringRange, shape: path, member: member)
    if !bounds.isNull { frame.pathOrigin = bounds.origin }
    return frame
}

public class CTFrame: Hashable {
    internal let range: CFRange
    internal let lines: [CTLine]
    internal let origins: [CGPoint]
    // The caller's path itself, which it may go on changing.
    internal let path: CGPath
    /// How far below the top of the frame each baseline lies.
    internal var baselines: [CGFloat] = []
    /// The descent of the last line, as the line height limits leave it.
    internal var lastDescent: CGFloat = 0
    /// The width a suggested size takes: each line with its indents.
    internal var extent: CGFloat = 0
    /// Where the text the frame shows ends; a truncated line's range stops before it.
    internal var visibleEnd: Int?
    // Where the line origins are measured from, when a path gave the frame.
    internal var pathOrigin = CGPoint.zero
    internal var visible: CFRange {
        CFRangeMake(range.location, visibleEnd.map { $0 - range.location }
            ?? lines.reduce(0) { $0 + $1.range.length })
    }

    internal init(range: CFRange, lines: [CTLine], origins: [CGPoint], path: CGPath) {
        self.range = range
        self.path = path
        self.lines = lines
        self.origins = origins
    }

    public static func == (lhs: CTFrame, rhs: CTFrame) -> Bool {
        lhs.range.location == rhs.range.location && lhs.range.length == rhs.range.length &&
        lhs.lines == rhs.lines && lhs.origins == rhs.origins
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

public func CTFrameGetLines(_ frame: CTFrame) -> CFArray { frame.lines as NSArray }
public func CTFrameGetLineOrigins(_ frame: CTFrame, _ range: CFRange, _ origins: UnsafeMutablePointer<CGPoint>) {
    let count = range.length == 0 ? frame.lines.count - range.location : range.length
    for index in 0..<count {
        origins[index] = frame.origins[range.location + index]
    }
}
public func CTFrameGetStringRange(_ frame: CTFrame) -> CFRange { frame.range }
public func CTFrameGetVisibleStringRange(_ frame: CTFrame) -> CFRange { frame.visible }
