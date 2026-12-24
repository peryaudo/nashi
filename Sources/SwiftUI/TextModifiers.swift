// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
internal import NashiFontBackend
internal import NashiRuntime

// The modifiers of docs/spec/SwiftUI/TextModifiers.md.

public extension View {
    nonisolated func lineLimit(_ number: Int?) -> some View { environment(\.lineLimit, number) }
    nonisolated func lineLimit(_ limit: PartialRangeFrom<Int>) -> some View {
        transformEnvironment(\.self) { ($0.lineLimit, $0.lineFloor) = (nil, limit.lowerBound) }
    }
    nonisolated func lineLimit(_ limit: PartialRangeThrough<Int>) -> some View { environment(\.lineLimit, limit.upperBound) }
    nonisolated func lineLimit(_ limit: ClosedRange<Int>) -> some View {
        transformEnvironment(\.self) { ($0.lineLimit, $0.lineFloor) = (limit.upperBound, limit.lowerBound) }
    }
    nonisolated func lineLimit(_ limit: Int, reservesSpace: Bool) -> some View {
        transformEnvironment(\.self) {
            $0.lineLimit = limit
            if reservesSpace { $0.lineFloor = limit }
        }
    }
    nonisolated func lineSpacing(_ lineSpacing: CGFloat) -> some View { environment(\.lineSpacing, lineSpacing) }
    nonisolated func minimumScaleFactor(_ factor: CGFloat) -> some View { environment(\.minimumScaleFactor, factor) }
    nonisolated func truncationMode(_ mode: Text.TruncationMode) -> some View { environment(\.truncationMode, mode) }
    nonisolated func fixedSize() -> some View { FixedSizeView(content: self, horizontal: true, vertical: true) }
    nonisolated func fixedSize(horizontal: Bool, vertical: Bool) -> some View {
        FixedSizeView(content: self, horizontal: horizontal, vertical: vertical)
    }
    nonisolated func textCase(_ textCase: Text.Case?) -> some View { environment(\.textCase, textCase) }
    nonisolated func kerning(_ kerning: CGFloat) -> some View { environment(\.textKerning, kerning) }
    nonisolated func underline(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) -> some View {
        environment(\.textUnderline, TextLineDecoration(isActive: isActive, pattern: pattern, color: color))
    }
    nonisolated func strikethrough(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) -> some View {
        environment(\.textStrikethrough, TextLineDecoration(isActive: isActive, pattern: pattern, color: color))
    }
    // The menu of a touch and hold is outside the area (docs/known-gaps/SwiftUI/TextModifiers.md).
    nonisolated func textSelection<S: TextSelectability>(_ selectability: S) -> some View { self }
}

extension Text {
    // The first of two settings on one text wins (SwiftUI/TextModifiers/kerning_precedence).
    private nonisolated func setting(_ change: (inout OwnTextModifiers) -> Void) -> Text {
        var result = self
        change(&result.own)
        return result
    }
    public nonisolated func kerning(_ kerning: CGFloat) -> Text { setting { $0.kerning = $0.kerning ?? kerning } }
    public nonisolated func underline(_ isActive: Bool = true, color: Color? = nil) -> Text {
        underline(isActive, pattern: .solid, color: color)
    }
    public nonisolated func underline(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern, color: Color? = nil) -> Text {
        setting { $0.underline = $0.underline ?? TextLineDecoration(isActive: isActive, pattern: pattern, color: color) }
    }
    public nonisolated func strikethrough(_ isActive: Bool = true, color: Color? = nil) -> Text {
        strikethrough(isActive, pattern: .solid, color: color)
    }
    public nonisolated func strikethrough(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern, color: Color? = nil) -> Text {
        setting { $0.strikethrough = $0.strikethrough ?? TextLineDecoration(isActive: isActive, pattern: pattern, color: color) }
    }

    public enum Case: Equatable, Hashable, Sendable {
        case uppercase
        case lowercase
    }

    public enum TruncationMode: Equatable, Hashable, Sendable {
        case head
        case tail
        case middle
    }

    public struct LineStyle {
        public struct Pattern: Sendable {
            /// The lengths of the strokes and gaps in line thicknesses; empty for an unbroken line.
            internal let dashes: [CGFloat]
            public static var solid: Text.LineStyle.Pattern { Pattern(dashes: []) }
            public static var dot: Text.LineStyle.Pattern { Pattern(dashes: [1, 1]) }
            public static var dash: Text.LineStyle.Pattern { Pattern(dashes: [3, 1]) }
            public static var dashDot: Text.LineStyle.Pattern { Pattern(dashes: [3, 1, 1, 1]) }
            public static var dashDotDot: Text.LineStyle.Pattern { Pattern(dashes: [3, 1, 1, 1, 1, 1]) }
        }
    }
}

private enum LineLimitKey: EnvironmentKey { static let defaultValue: Int? = nil }
private enum LineFloorKey: EnvironmentKey { static let defaultValue: Int? = nil }
private enum LineSpacingKey: EnvironmentKey { static let defaultValue: CGFloat = 0 }
private enum ScaleFactorKey: EnvironmentKey { static let defaultValue: CGFloat = 1 }
private enum TruncationModeKey: EnvironmentKey { static let defaultValue = Text.TruncationMode.tail }
private enum TextCaseKey: EnvironmentKey { static let defaultValue: Text.Case? = nil }
private enum TextKerningKey: EnvironmentKey { static let defaultValue: CGFloat = 0 }
private enum TextUnderlineKey: EnvironmentKey { static let defaultValue: TextLineDecoration? = nil }
private enum TextStrikethroughKey: EnvironmentKey { static let defaultValue: TextLineDecoration? = nil }

extension EnvironmentValues {
    public var lineLimit: Int? {
        get { self[LineLimitKey.self] }
        set { self[LineLimitKey.self] = newValue }
    }
    /// The lines a range or a reserving limit keeps room for.
    internal var lineFloor: Int? {
        get { self[LineFloorKey.self] }
        set { self[LineFloorKey.self] = newValue }
    }
    public var lineSpacing: CGFloat {
        get { self[LineSpacingKey.self] }
        set { self[LineSpacingKey.self] = newValue }
    }
    public var minimumScaleFactor: CGFloat {
        get { self[ScaleFactorKey.self] }
        set { self[ScaleFactorKey.self] = newValue > 0 && newValue <= 1 ? newValue : 1 }
    }
    public var truncationMode: Text.TruncationMode {
        get { self[TruncationModeKey.self] }
        set { self[TruncationModeKey.self] = newValue }
    }
    public var textCase: Text.Case? {
        get { self[TextCaseKey.self] }
        set { self[TextCaseKey.self] = newValue }
    }
    internal var textKerning: CGFloat {
        get { self[TextKerningKey.self] }
        set { self[TextKerningKey.self] = newValue }
    }
    internal var textUnderline: TextLineDecoration? {
        get { self[TextUnderlineKey.self] }
        set { self[TextUnderlineKey.self] = newValue }
    }
    internal var textStrikethrough: TextLineDecoration? {
        get { self[TextStrikethroughKey.self] }
        set { self[TextStrikethroughKey.self] = newValue }
    }
}

public protocol TextSelectability {
    static var allowsSelection: Bool { get }
}

public struct EnabledTextSelectability: TextSelectability {
    public static var allowsSelection: Bool { true }
}

public struct DisabledTextSelectability: TextSelectability {
    public static var allowsSelection: Bool { false }
}

public extension TextSelectability where Self == EnabledTextSelectability {
    static var enabled: EnabledTextSelectability { EnabledTextSelectability() }
}

public extension TextSelectability where Self == DisabledTextSelectability {
    static var disabled: DisabledTextSelectability { DisabledTextSelectability() }
}

internal struct TextLineDecoration: Equatable, Sendable {
    var isActive: Bool
    var pattern: Text.LineStyle.Pattern
    var color: Color?

    static func == (left: Self, right: Self) -> Bool {
        left.isActive == right.isActive && left.pattern.dashes == right.pattern.dashes && left.color == right.color
    }
}

/// What a text itself asks, which wins over what the views around it ask.
@usableFromInline internal struct OwnTextModifiers: Equatable, Sendable {
    @usableFromInline init() {}
    var kerning: CGFloat?
    var underline: TextLineDecoration?
    var strikethrough: TextLineDecoration?
}

/// Everything beside its font that changes how one text is laid out and drawn.
internal struct TextLayoutModifiers {
    var lineLimit: Int?
    var lineFloor: Int?
    var spacing: CGFloat = 0
    var scaleFactor: CGFloat = 1
    var truncation = Text.TruncationMode.tail
    var textCase: Text.Case?
    var locale = Locale(identifier: "")
    var kerning: CGFloat = 0
    var underline: TextLineDecoration?
    var strikethrough: TextLineDecoration?

    init() {}

    init(_ text: Text, in environment: EnvironmentValues) {
        lineLimit = environment.lineLimit
        lineFloor = environment.lineFloor
        let spacing = environment.lineSpacing
        self.spacing = spacing.isFinite && spacing > 0 ? spacing : 0
        scaleFactor = environment.minimumScaleFactor
        truncation = environment.truncationMode
        textCase = environment.textCase
        locale = environment.locale
        let kerning = text.own.kerning ?? environment.textKerning
        self.kerning = kerning.isFinite ? kerning : 0
        underline = text.own.underline ?? environment.textUnderline
        strikethrough = text.own.strikethrough ?? environment.textStrikethrough
    }

    func cased(_ text: String) -> String {
        switch textCase {
        case .uppercase: return text.uppercased(with: locale)
        case .lowercase: return text.lowercased(with: locale)
        case nil: return text
        }
    }

    /// The width of `line` whose glyphs advance by `advance`: the kerning follows every character.
    func kerned(_ advance: CGFloat, _ line: String) -> CGFloat {
        kerning == 0 ? advance : max(0, advance + kerning * CGFloat(line.count))
    }

    /// The lines shown of those the proposed height holds; a limit below one means one.
    func limited(_ lines: Int) -> Int {
        lineLimit.map { min(lines, max(1, $0)) } ?? lines
    }

    /// The height of `lines` lines, or of the reserved ones, which have the font's leading and no
    /// spacing (SwiftUI/TextModifiers/line_limit_reserved_fractional_height).
    func height(of lines: Int, in stack: TextLineStack, font: UIFont) -> CGFloat {
        let height = stack.height(of: lines)
        guard let lineFloor, lineFloor > 1 else { return height }
        return max(height, CGFloat(lineFloor - 1) * (font.lineHeight + font.leading) + font.lineHeight)
    }
}

extension Text {
    /// The layout under a minimum scale factor: that of the largest size in quarter points, down
    /// to the factor's, at which no line is cut; the factor's size where none is.
    @MainActor static func scaledLayout(_ text: String, font: UIFont, face: FontFace, proposal: CGSize, alignment: TextAlignment,
                                        direction: LayoutDirection, modifiers: TextLayoutModifiers) -> TextLayoutResult {
        var fixed = modifiers
        (fixed.scaleFactor, fixed.textCase) = (1, nil)
        func laid(_ size: CGFloat) -> TextLayoutResult {
            layout(text, font: size == font.pointSize ? font : font.withSize(size), face: face, proposal: proposal,
                   alignment: alignment, direction: direction, modifiers: fixed)
        }
        let full = laid(font.pointSize)
        let least = font.pointSize * modifiers.scaleFactor
        guard full.truncated, least > 0, let low = Int(exactly: (least * 4).rounded(.up)),
              let high = Int(exactly: (font.pointSize * 4).rounded(.down)), low <= high else {
            return full.truncated && least > 0 ? laid(least) : full
        }
        var best: TextLayoutResult?
        var (from, to) = (low, high)
        while from <= to {
            let middle = from + (to - from) / 2
            let candidate = laid(CGFloat(middle) / 4)
            if candidate.truncated { to = middle - 1 } else { (best, from) = (candidate, middle + 1) }
        }
        return best ?? laid(least)
    }

    /// The proposal to lay a drawn text out under: the one its rect answers, else the rect's size.
    @MainActor static func drawingProposal(_ text: String, font: UIFont, face: FontFace, proposal: CGSize, size: CGSize,
                                           alignment: TextAlignment, direction: LayoutDirection,
                                           modifiers: TextLayoutModifiers) -> CGSize {
        measure(text, font: font, face: face, proposal: proposal, alignment: alignment, direction: direction,
                modifiers: modifiers) == size ? proposal : size
    }
}

/// The last line shown where lines are left out: `rest`, what is left of its paragraph, cut to fit
/// `limit` with an ellipsis. Under `head` and `middle` a rest that fits gets none
/// (SwiftUI/TextModifiers/truncation_explicit_breaks).
@MainActor internal func truncatedLine(_ rest: Substring, mode: Text.TruncationMode, limit: CGFloat,
                                       width: (String) -> CGFloat) -> (String, CGFloat) {
    func measured(_ line: String) -> (String, CGFloat) { (line, width(line)) }
    let ellipsis = "\u{2026}"
    func trimmedEnd(_ text: Substring) -> Substring {
        var kept = text
        while kept.last?.isWhitespace == true { kept.removeLast() }
        return kept
    }
    func suffix(_ count: Int) -> Substring { rest.suffix(count).drop(while: \.isWhitespace) }
    if mode != .tail {
        let whole = measured(String(trimmedEnd(rest)))
        if whole.1 <= limit { return whole }
    }
    switch mode {
    case .tail:
        return truncatedTail(rest, limit: limit, width: width)
    case .head:
        let count = longest(rest.count) { width(ellipsis + suffix($0)) <= limit }
        return measured(ellipsis + suffix(count))
    case .middle:
        // The front takes what fits half the room beside the ellipsis, the end what is left
        // (SwiftUI/TextModifiers/truncation_middle_single_word).
        let half = (limit - width(ellipsis)) / 2
        let front = trimmedEnd(rest.prefix(longest(rest.count) { width(String(rest.prefix($0))) <= half })) + ellipsis
        let room = rest.count - front.count + 1
        let count = longest(max(0, room)) { width(String(front + suffix($0))) <= limit }
        return measured(String(front + suffix(count)))
    }
}

/// The greatest number up to `limit` that fits, where all below one that fits do; 0 where none does.
/// It tries no more than a few times what fits.
private func longest(_ limit: Int, fits: (Int) -> Bool) -> Int {
    var low = 0, stride = 1
    var over = limit + 1
    while over > limit && low < limit {
        let next = min(limit, low + stride)
        if fits(next) { (low, stride) = (next, stride * 2) } else { over = next }
    }
    while over - low > 1 && over <= limit {
        let middle = low + (over - low) / 2
        if fits(middle) { low = middle } else { over = middle }
    }
    return low
}

/// Fills the glyphs of `text` with the kerning after every character, from the context's origin in
/// font units, and returns their advance.
internal func fillKernedRun(_ text: String, face: FontFace, kerning: CGFloat, in context: CGContext,
                            fill: (CGContext, [(UInt8, [CGPoint])]) -> Void) -> CGFloat {
    var pen: CGFloat = 0
    for character in text {
        let cluster = String(character)
        fill(context, face.outlines(cluster).map { kind, points in (kind, points.map { CGPoint(x: $0.x + pen, y: $0.y) }) })
        pen += face.measure(cluster, member: "Text glyph outlines").0 + kerning
    }
    return pen
}

/// Draws a line's underline and strikethrough into its image, whose y axis points up. `top` is
/// the line's top below the image's top edge, `start` its left end.
@MainActor internal func drawDecorations(_ modifiers: TextLayoutModifiers, in context: CGContext, font: UIFont, face: FontFace,
                                         start: CGFloat, width: CGFloat, top: CGFloat, height: CGFloat,
                                         color: UIColor, environment: EnvironmentValues) {
    let scale = UIScreen.main.scale
    let unit = font.pointSize / CGFloat(face.units)
    guard width > 0, modifiers.underline?.isActive == true || modifiers.strikethrough?.isActive == true else { return }
    guard let position = face.underlinePosition, let size = face.underlineThickness, size > 0 else {
        NashiRuntime.nashiUnimplemented(modifiers.underline?.isActive == true ? "View.underline(_:pattern:color:)" : "View.strikethrough(_:pattern:color:)")
    }
    let thickness = (size * unit * scale).rounded(.up) / scale
    let baseline = top + (font.ascender * scale).rounded() / scale
    func stroke(_ decoration: TextLineDecoration, at y: CGFloat) {
        context.setFillColor((decoration.color.map { environment.resolved($0.uiColor) } ?? color).cgColor)
        let end = start + width.rounded(.up)
        let dashes = decoration.pattern.dashes.map { $0 * thickness }
        var x = start, index = 0
        while x < end {
            let length = dashes.isEmpty ? end - x : min(dashes[index % dashes.count], end - x)
            if index % 2 == 0 { context.fill(CGRect(x: x, y: height - y - thickness, width: length, height: thickness)) }
            x += dashes.isEmpty ? length : dashes[index % dashes.count]
            index += 1
        }
    }
    if let underline = modifiers.underline, underline.isActive {
        // The underline's middle is the font's position and half its thickness below the baseline.
        let offset = (abs(position) + size / 2) * unit
        stroke(underline, at: baseline + (offset * scale).rounded(.up) / scale)
    }
    if let strikethrough = modifiers.strikethrough, strikethrough.isActive {
        let middle = baseline - font.xHeight / 2
        stroke(strikethrough, at: ((middle - thickness / 2) * scale).rounded() / scale)
    }
}

/// The answers of a horizontal stack to draw with: those of its rect's width, or of the wider
/// proposal where only they fill the rect again, as under a minimum scale factor
/// (SwiftUI/TextModifiers/scale_factor_in_row).
@MainActor internal func stackAnswers(_ sizes: (CGSize) -> ([CGSize], [CGSize], CGSize), offer: CGSize, rect: CGRect,
                                      proposal: CGSize, horizontal: Bool) -> ([CGSize], [CGSize], CGSize) {
    let answers = sizes(offer)
    guard horizontal, answers.2.width != rect.width, proposal.width.isFinite, proposal.width > rect.width else { return answers }
    let proposed = sizes(CGSize(width: proposal.width, height: offer.height))
    return proposed.2.width == rect.width ? proposed : answers
}

/// `View.fixedSize`: the view is proposed no size on the fixed axes.
internal nonisolated struct FixedSizeView<Content: View>: View, LayoutView {
    let content: Content
    let horizontal: Bool
    let vertical: Bool
    var body: Never { NashiRuntime.nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        @MainActor func proposed(_ offer: CGSize) -> CGSize {
            CGSize(width: horizontal ? .nan : offer.width, height: vertical ? .nan : offer.height)
        }
        @MainActor func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.members = layout.members?.map(wrap)
            result.sizing = { layout.size(proposed($0)) }
            result.draw = { rect, proposal in layout.draw(rect, proposed(proposal)) }
            return result
        }
        return wrap(child)
    }
}
