// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/TextContents.md: formatted values, dates with a style, attributed strings,
// Markdown, texts inside texts, the SwiftUI attribute scope, and how texts of styled parts are
// laid out and drawn.

import Foundation
import UIKit
import CoreGraphics
internal import NashiFontBackend
internal import NashiRuntime
internal import CNashiMarkdown

@_silgen_name("_NashiFillGlyphOutlines")
private func nashiFillGlyphOutlines(_ context: CGContext, _ commands: [(UInt8, [CGPoint])])

@_silgen_name("_NashiFontFace")
private func nashiFontFace(_ font: UIFont) -> AnyObject

private enum TimeZoneKey: EnvironmentKey { static let defaultValue: TimeZone? = nil }

extension EnvironmentValues {
    /// The zone dates are shown in: the process's default where none is written (TextContents/date_style_zone).
    public var timeZone: TimeZone {
        get { self[TimeZoneKey.self] ?? NSTimeZone.default }
        set { self[TimeZoneKey.self] = newValue }
    }

    /// The zone a view or the app wrote, which a format's own gives way to.
    internal var writtenTimeZone: TimeZone? { self[TimeZoneKey.self] }
}

extension Text {
    public struct DateStyle: Codable, Equatable, Sendable {
        // The stored number is what the style encodes as (date_style_coding).
        private let storage: Int
        private init(_ storage: Int) { self.storage = storage }
        public static var time: DateStyle { DateStyle(0) }
        public static var date: DateStyle { DateStyle(1) }
        public static var relative: DateStyle { DateStyle(2) }
        public static var offset: DateStyle { DateStyle(3) }
        public static var timer: DateStyle { DateStyle(4) }
    }

    public struct LineStyle: Hashable, Sendable {
        public struct Pattern: Sendable {
            internal let bits: Int
            /// The lengths of the strokes and gaps in line thicknesses, empty for an unbroken line
            /// (SwiftUI/TextModifiers/underline_drawn_place, SwiftUI/TextContents/attributed_line_patterns).
            internal var dashes: [CGFloat] {
                switch bits {
                case 0: return []
                case NSUnderlineStyle.patternDot.rawValue: return [3, 3]
                case NSUnderlineStyle.patternDash.rawValue: return [10, 5]
                case NSUnderlineStyle.patternDashDot.rawValue: return [10, 3, 3, 3]
                case NSUnderlineStyle.patternDashDotDot.rawValue: return [10, 3, 3, 3, 3, 3]
                default: nashiUnimplemented("Text.LineStyle.Pattern")
                }
            }
            public static var solid: Pattern { Pattern(bits: 0) }
            public static var dot: Pattern { Pattern(bits: NSUnderlineStyle.patternDot.rawValue) }
            public static var dash: Pattern { Pattern(bits: NSUnderlineStyle.patternDash.rawValue) }
            public static var dashDot: Pattern { Pattern(bits: NSUnderlineStyle.patternDashDot.rawValue) }
            public static var dashDotDot: Pattern { Pattern(bits: NSUnderlineStyle.patternDashDotDot.rawValue) }
        }

        // An `NSUnderlineStyle`'s bits.
        fileprivate let bits: Int
        fileprivate let color: Color?

        public init(pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) {
            (bits, self.color) = (NSUnderlineStyle.single.rawValue | pattern.bits, color)
        }

        // Thick, double and by-word lines are styles this type has not (line_style_from_underline_style).
        public init?(nsUnderlineStyle: NSUnderlineStyle) {
            // The double style's own bit: its raw value holds the single style's too.
            let lacking = NSUnderlineStyle.thick.rawValue | (NSUnderlineStyle.double.rawValue & ~NSUnderlineStyle.single.rawValue)
                | NSUnderlineStyle.byWord.rawValue
            guard nsUnderlineStyle.rawValue != 0, nsUnderlineStyle.rawValue & lacking == 0 else { return nil }
            (bits, color) = (nsUnderlineStyle.rawValue, nil)
        }

        public static var single: LineStyle { LineStyle() }

        /// The line this style draws; a pattern without a line style draws none.
        fileprivate var decoration: TextLineDecoration? {
            // The bits of the line styles, and those of the patterns.
            guard bits & 0xF != 0 else { return nil }
            return TextLineDecoration(isActive: true, pattern: Pattern(bits: bits & 0x700), color: color)
        }
    }

    public init<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == String {
        self.init(source: .formatted(FormattedValue(input, format: format) { AttributedString($0.format(input)) }))
    }

    public init<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == AttributedString {
        self.init(source: .formatted(FormattedValue(input, format: format) { $0.format(input) }))
    }

    public init(_ date: Date, style: Text.DateStyle) {
        self.init(source: .date(date, style))
    }

    // Disfavored so that a literal stays a localization key.
    @_disfavoredOverload public init(_ attributedContent: AttributedString) {
        self.init(source: .attributed(attributedContent))
    }

    private init(source: TextSource) {
        self.init(verbatim: "")
        self.source = source
    }

    public static func + (lhs: Text, rhs: Text) -> Text {
        Text(source: .sum(lhs, rhs))
    }

    // The first color set on a text wins, as with `foregroundStyle`; nil sets none.
    public nonisolated func foregroundColor(_ color: Color?) -> Text {
        guard foreground == nil, let color else { return self }
        return composingForeground(color)
    }
}

extension LocalizedStringKey.StringInterpolation {
    public mutating func appendInterpolation(_ text: Text) {
        pieces[arguments.count] = text
        parts.append("%@")
        arguments.append("")
    }

    public mutating func appendInterpolation(_ attributedString: AttributedString) {
        appendInterpolation(Text(attributedString))
    }

    public mutating func appendInterpolation(_ attributedSubstring: AttributedSubstring) {
        appendInterpolation(Text(AttributedString(attributedSubstring)))
    }

    public mutating func appendInterpolation<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == String {
        appendInterpolation(Text(input, format: format))
    }

    public mutating func appendInterpolation<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == AttributedString {
        appendInterpolation(Text(input, format: format))
    }

    public mutating func appendInterpolation(_ date: Date, style: Text.DateStyle) {
        appendInterpolation(Text(date, style: style))
    }
}

extension AttributeScopes {
    public struct SwiftUIAttributes: AttributeScope {
        public let font: FontAttribute
        public let foregroundColor: ForegroundColorAttribute
        public let backgroundColor: BackgroundColorAttribute
        public let strikethroughStyle: StrikethroughStyleAttribute
        public let underlineStyle: UnderlineStyleAttribute
        public let kern: KerningAttribute
        public let tracking: TrackingAttribute
        public let baselineOffset: BaselineOffsetAttribute
        public let foundation: AttributeScopes.FoundationAttributes

        @frozen public enum FontAttribute: AttributedStringKey {
            public typealias Value = Font
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.Font" }
        }

        @frozen public enum ForegroundColorAttribute: AttributedStringKey {
            public typealias Value = Color
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.ForegroundColor" }
        }

        @frozen public enum BackgroundColorAttribute: AttributedStringKey {
            public typealias Value = Color
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.BackgroundColor" }
        }

        @frozen public enum StrikethroughStyleAttribute: AttributedStringKey {
            public typealias Value = Text.LineStyle
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.StrikethroughStyle" }
        }

        @frozen public enum UnderlineStyleAttribute: AttributedStringKey {
            public typealias Value = Text.LineStyle
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.UnderlineStyle" }
        }

        @frozen public enum KerningAttribute: AttributedStringKey {
            public typealias Value = CGFloat
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.Kern" }
        }

        @frozen public enum TrackingAttribute: AttributedStringKey {
            public typealias Value = CGFloat
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.Tracking" }
        }

        @frozen public enum BaselineOffsetAttribute: AttributedStringKey {
            public typealias Value = CGFloat
            // The names the oracle gives (docs/spec/SwiftUI/TextContents.md, U23).
            public static var name: String { "SwiftUI.BaselineOffset" }
        }
    }

    public var swiftUI: SwiftUIAttributes.Type { SwiftUIAttributes.self }
}

extension AttributeDynamicLookup {
    public subscript<T: AttributedStringKey>(dynamicMember keyPath: KeyPath<AttributeScopes.SwiftUIAttributes, T>) -> T {
        self[T.self]
    }
}

// MARK: - Contents

/// What a `Text` shows besides a verbatim or looked-up string.
@usableFromInline internal indirect enum TextSource: Equatable, @unchecked Sendable {
    case formatted(FormattedValue)
    case date(Date, Text.DateStyle)
    case attributed(AttributedString)
    case sum(Text, Text)
}

/// A value and its format, equal where both are.
@usableFromInline internal struct FormattedValue: Equatable, @unchecked Sendable {
    private let format: AnyHashable
    private let input: Any
    private let equalsInput: (Any) -> Bool
    fileprivate let attributed: (Locale, TimeZone?) -> AttributedString

    // The environment's locale replaces the format's own (format_number_locale), and a written time
    // zone that of a date format (format_date_zone).
    fileprivate init<F: FormatStyle>(_ input: F.FormatInput, format: F, make: @escaping (F) -> AttributedString)
    where F.FormatInput: Equatable {
        self.format = AnyHashable(format)
        self.input = input
        equalsInput = { ($0 as? F.FormatInput) == input }
        attributed = { locale, zone in
            var format = format.locale(locale)
            if let zone, var dates = format as? Date.FormatStyle {
                dates.timeZone = zone
                format = dates as! F
            }
            return make(format)
        }
    }

    @usableFromInline static func == (lhs: FormattedValue, rhs: FormattedValue) -> Bool {
        lhs.format == rhs.format && lhs.equalsInput(rhs.input)
    }
}

public extension Text {
    nonisolated func tracking(_ tracking: CGFloat) -> Text {
        var result = self
        result.own.tracking = result.own.tracking ?? tracking
        return result
    }

    nonisolated func baselineOffset(_ baselineOffset: CGFloat) -> Text {
        var result = self
        result.own.baselineOffset = result.own.baselineOffset ?? baselineOffset
        return result
    }
}

/// A stretch of a text before its environment gives it a font and a color.
private struct TextPart {
    var string: String
    // From the attributed string or the Markdown the part comes from.
    var attributeFont: Font? = nil
    var color: Color? = nil
    var background: Color? = nil
    var underline: Text.LineStyle? = nil
    var strikethrough: Text.LineStyle? = nil
    var kern: CGFloat? = nil
    var tracking: CGFloat? = nil
    var baselineOffset: CGFloat? = nil
    var code = false
    var link = false
    // From the modifiers of the texts the part is in, the innermost first.
    var font: Font?? = nil
    var styling = TextStyling()
    var weight: Font.Weight? = nil
    var paint: ForegroundPaint? = nil
    // What `Text.kerning`, `underline` and `strikethrough` set on those texts.
    var own = OwnTextModifiers()

    /// The part inside a text with these modifiers: what the part has already set wins.
    mutating func take(_ text: Text) {
        font = font ?? text.selectedFont
        // A part with a boldness of its own takes neither from around it (nested_style_precedence).
        if styling.bold == nil && weight == nil { (styling.bold, weight) = (text.styling.bold, text.weight) }
        styling.italic = styling.italic ?? text.styling.italic
        styling.monospacedDigit = styling.monospacedDigit || text.styling.monospacedDigit
        paint = paint.map { $0.over(text.foreground) } ?? text.foreground
        take(text.own)
    }

    private mutating func take(_ outer: OwnTextModifiers) {
        own.kerning = own.kerning ?? outer.kerning
        own.tracking = own.tracking ?? outer.tracking
        own.baselineOffset = own.baselineOffset ?? outer.baselineOffset
        own.underline = own.underline ?? outer.underline
        own.strikethrough = own.strikethrough ?? outer.strikethrough
    }

    /// The part where a Markdown or interpolating part around it adds its styles.
    mutating func take(_ outer: TextPart) {
        attributeFont = attributeFont ?? outer.attributeFont
        color = color ?? outer.color
        background = background ?? outer.background
        underline = underline ?? outer.underline
        strikethrough = strikethrough ?? outer.strikethrough
        kern = kern ?? outer.kern
        tracking = tracking ?? outer.tracking
        baselineOffset = baselineOffset ?? outer.baselineOffset
        code = code || outer.code
        link = link || outer.link
        styling = styling.over(outer.styling)
        take(outer.own)
    }
}

private func attributedParts(_ string: AttributedString) -> [TextPart] {
    string.runs.map { run in
        var part = TextPart(string: String(string[run.range].characters))
        part.attributeFont = run.font
        part.color = run.foregroundColor
        part.background = run.backgroundColor
        part.underline = run.underlineStyle
        part.strikethrough = run.strikethroughStyle
        part.kern = run.kern
        part.tracking = run.tracking
        part.baselineOffset = run.baselineOffset
        part.link = run.link != nil
        return part
    }
}

// MARK: - Markdown

private func mayStyle(_ markdown: String) -> Bool {
    markdown.utf8.contains { "*_~`[<&\\".utf8.contains($0) }
}

private func markdownParts(_ markdown: String) -> [TextPart] {
    final class Parts { var all: [TextPart] = [] }
    let parts = Parts()
    var source = markdown
    let status = source.withUTF8 { bytes in
        bytes.withMemoryRebound(to: CChar.self) { characters in
            nashi_markdown_inline(characters.baseAddress, characters.count, { context, text, length, styles, destination in
                guard let context, let text else { return }
                let string = String(decoding: UnsafeRawBufferPointer(start: text, count: length), as: UTF8.self)
                var part = TextPart(string: string)
                if styles & UInt32(NASHI_MARKDOWN_EMPHASIZED) != 0 { part.styling.italic = true }
                if styles & UInt32(NASHI_MARKDOWN_STRONG) != 0 { part.styling.bold = true }
                if styles & UInt32(NASHI_MARKDOWN_STRIKETHROUGH) != 0 { part.strikethrough = .single }
                part.code = styles & UInt32(NASHI_MARKDOWN_CODE) != 0
                part.link = destination != nil
                Unmanaged<Parts>.fromOpaque(context).takeUnretainedValue().all.append(part)
            }, Unmanaged.passUnretained(parts).toOpaque())
        }
    }
    precondition(status == 0, "nashi: the Markdown parser could not be made")
    return parts.all
}

/// Calls `literal` with the text between the specifiers of a format, and `specifier` with each one.
private func scanFormat(_ format: String, literal: (Substring) -> Void, specifier: (String) -> Void) {
    var rest = format[...]
    while let percent = rest.firstIndex(of: "%") {
        literal(rest[..<percent])
        var end = rest.index(after: percent)
        // Position, flags, width, precision and length, up to the conversion.
        while end < rest.endIndex, "0123456789$.+-# 'lhqzjtL".contains(rest[end]) { end = rest.index(after: end) }
        guard end < rest.endIndex, "@dDiuUxXoOfFeEgGaAcCsSp%".contains(rest[end]) else {
            literal(rest[percent..<end])
            rest = rest[end...]
            continue
        }
        specifier(String(rest[percent...end]))
        rest = rest[rest.index(after: end)...]
    }
    literal(rest)
}

/// The format with every specifier's argument position written in it, in the order of the source:
/// Markdown does not show every specifier, one in a link's destination for one.
private func numbered(_ format: String) -> String {
    var result = ""
    var next = 0
    scanFormat(format, literal: { result += $0 }, specifier: { specifier in
        guard !specifier.hasSuffix("%"), !specifier.contains("$") else { return result += specifier }
        next += 1
        result += "%\(next)$" + specifier.dropFirst()
    })
    return result
}

/// Puts the arguments at the specifiers of a format, each in the style of the part that names it.
private struct Substitution {
    let arguments: [any CVarArg]
    let pieces: [Int: Text]
    let environment: EnvironmentValues
    var parts: [TextPart] = []

    mutating func append(_ part: TextPart) {
        var literal = ""
        func flush() {
            guard !literal.isEmpty else { return }
            var piece = part
            piece.string = literal
            parts.append(piece)
            literal = ""
        }
        scanFormat(part.string, literal: { literal += $0 }, specifier: { specifier in
            var specifier = specifier
            if specifier.hasSuffix("%") {
                literal += "%"
                return
            }
            // `numbered` wrote a position in each specifier that had none.
            guard let dollar = specifier.firstIndex(of: "$"),
                  let number = Int(specifier[specifier.index(after: specifier.startIndex)..<dollar]),
                  arguments.indices.contains(number - 1) else {
                nashiUnimplemented("Text(_:) with a specifier without an argument")
            }
            let position = number - 1
            specifier.removeSubrange(specifier.index(after: specifier.startIndex)...dollar)
            if let text = pieces[position] {
                flush()
                for var inner in text.parts(in: environment) {
                    inner.take(part)
                    parts.append(inner)
                }
            } else {
                literal += String(format: specifier, locale: environment.locale, arguments: [arguments[position]])
            }
        })
        flush()
    }
}

extension Text {
    /// The parts of this text, with the modifiers set on it and inside it.
    fileprivate func parts(in environment: EnvironmentValues) -> [TextPart] {
        var parts: [TextPart]
        switch source {
        case .sum(let first, let second):
            parts = first.parts(in: environment) + second.parts(in: environment)
        case .formatted(let value):
            parts = attributedParts(value.attributed(environment.locale, environment.writtenTimeZone))
        case .date(let date, let style):
            parts = [TextPart(string: dateString(date, style: style, locale: environment.locale, zone: environment.timeZone, now: Date()))]
        case .attributed(let string):
            parts = attributedParts(string)
        case nil:
            guard let localized else {
                parts = [TextPart(string: content)]
                break
            }
            var format = translatedFormat(localized, in: environment)
            if !localized.arguments.isEmpty { format = numbered(format) }
            let marked = mayStyle(format) ? markdownParts(format) : [TextPart(string: format)]
            if localized.arguments.isEmpty {
                // A key without arguments is no format: its percent signs stand for themselves.
                parts = marked
            } else {
                var substitution = Substitution(arguments: localized.arguments, pieces: localized.pieces, environment: environment)
                for part in marked { substitution.append(part) }
                parts = substitution.parts
            }
        }
        for index in parts.indices { parts[index].take(self) }
        return parts
    }

    /// Whether the text needs more than one string in one style: nil for a verbatim or plain
    /// looked-up string, which `Text` shows by itself.
    fileprivate func styledParts(in environment: EnvironmentValues) -> [TextPart]? {
        if source == nil && (own.baselineOffset ?? 0) == 0 {
            guard let localized, !localized.pieces.isEmpty || mayStyle(translatedFormat(localized, in: environment)) else { return nil }
        }
        return parts(in: environment)
    }

    /// The characters of a text whose contents are not one plain string.
    internal func richContent(in environment: EnvironmentValues) -> String? {
        styledParts(in: environment)?.map(\.string).joined()
    }
}

// MARK: - Dates

private func dateString(_ date: Date, style: Text.DateStyle, locale: Locale, zone: TimeZone, now: Date) -> String {
    var calendar = locale.calendar
    calendar.timeZone = zone
    calendar.locale = locale
    let distance = date.timeIntervalSince(now)
    guard distance.isFinite, abs(distance) < 1e11 else { nashiUnimplemented("Text(_:style:) with a date outside the calendar") }
    let seconds = Int64(abs(distance))
    switch style {
    case .date, .time:
        // The formatter's long date and short time (date_and_time_styles_in_more_locales).
        let formatter = DateFormatter()
        (formatter.locale, formatter.calendar, formatter.timeZone) = (locale, calendar, zone)
        (formatter.dateStyle, formatter.timeStyle) = style == .date ? (.long, .none) : (.none, .short)
        return formatter.string(from: date)
    case .timer:
        // Counts down to a date and up from it, without a sign (date_style_timer).
        return Duration.seconds(seconds).formatted(.time(pattern: seconds < 3600 ? .minuteSecond : .hourMinuteSecond).locale(locale))
    case .relative:
        // The largest unit and the next one, without a direction (date_style_relative). A zero
        // unit of time stays; a zero one beside days or more goes (date_style_unit_boundaries).
        return unitsString(from: date, to: now, calendar: calendar, locale: locale, count: 2, wide: false)
    case .offset:
        // How far now is from the date: negative before it (date_style_relative_strings_in_title).
        let sign = distance > 0 ? "\u{2212}" : "+"
        return sign + unitsString(from: date, to: now, calendar: calendar, locale: locale, count: 1, wide: true)
    default:
        nashiUnimplemented("Text.DateStyle")
    }
}

/// The distance in its `count` largest units, from the first that is not zero. The calendar counts
/// from the shown date to now (date_style_relative_two_units).
private func unitsString(from start: Date, to end: Date, calendar: Calendar, locale: Locale, count: Int, wide: Bool) -> String {
    let order: [(component: Calendar.Component, unit: NSCalendar.Unit)] = [
        (.year, .year), (.month, .month), (.day, .day), (.hour, .hour), (.minute, .minute), (.second, .second),
    ]
    let distance = calendar.dateComponents(Set(order.map(\.component)), from: start, to: end)
    let first = order.firstIndex { distance.value(for: $0.component) != 0 } ?? order.count - 1
    var components = DateComponents()
    var allowed: NSCalendar.Unit = []
    for (index, unit) in order.enumerated() where index >= first && index < first + count {
        if index > first && first <= 2 && distance.value(for: unit.component) == 0 { continue }
        components.setValue(abs(distance.value(for: unit.component) ?? 0), for: unit.component)
        allowed.formUnion(unit.unit)
    }
    var localized = calendar
    localized.locale = locale
    let formatter = DateComponentsFormatter()
    formatter.calendar = localized
    formatter.unitsStyle = wide ? .full : .short
    formatter.allowedUnits = allowed
    formatter.zeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior()
    guard let string = formatter.string(from: components) else { nashiUnimplemented("Text(_:style:)") }
    return string
}

extension Text {
    /// The seconds until a shown date of a relative style can read otherwise, nil where no part
    /// shows one.
    fileprivate func untilChange(in environment: EnvironmentValues, now: Date) -> TimeInterval? {
        switch source {
        case .date(let date, let style):
            guard style == .relative || style == .offset || style == .timer else { return nil }
            let distance = date.timeIntervalSince(now)
            // The string changes where the distance crosses a whole second.
            let part = abs(distance) - abs(distance).rounded(.down)
            return (distance > 0 ? part : 1 - part) + 0.001
        case .sum(let first, let second):
            return [first.untilChange(in: environment, now: now), second.untilChange(in: environment, now: now)].compactMap { $0 }.min()
        case nil:
            return localized?.pieces.values.compactMap { $0.untilChange(in: environment, now: now) }.min()
        default:
            return nil
        }
    }
}

/// Lays a text with a relative date out again when its string can have changed, with no state change.
@MainActor private final class TextClock {
    private var timer: Timer?
    private weak var node: ViewNode?

    init(node: ViewNode) { self.node = node }

    func arm(after interval: TimeInterval) {
        timer?.invalidate()
        let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.timer = nil
                guard let node = self?.node, node.engine?.host?.window != nil else { return }
                node.inputChanged()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }
}

// MARK: - Menlo

/// The metrics of Menlo-Regular per point, which iOS gives code in a font of its own and U+202F
/// where a named face lacks it (CoreText/Typesetter/fallback_narrow_no_break_space,
/// TextContents/attributed_intent_emphasis). Nashi has no such face and draws with its monospaced one.
private enum Menlo {
    static let ascender: CGFloat = 1901.0 / 2048
    static let descender: CGFloat = 483.0 / 2048
    static let advance: CGFloat = 1233.0 / 2048
}

extension Text {
    /// How far a fallback run of a text asked for in `face` reaches.
    static func advance(of run: (face: FontFace, text: String), asked face: FontFace, font: UIFont) -> CGFloat {
        func measured(_ text: String) -> CGFloat {
            run.face.measure(text, member: "Text glyph measurement").0 * font.pointSize / CGFloat(run.face.units)
        }
        var length = measured(run.text)
        let narrow = run.text.unicodeScalars.count { $0 == "\u{202F}" }
        if narrow > 0 && run.face !== face && !font.fontName.hasPrefix("NashiSystem") {
            length += CGFloat(narrow) * (Menlo.advance * font.pointSize - measured("\u{202F}"))
        }
        return length
    }
}

// MARK: - Styled runs

private struct Decoration: Equatable {
    var color: UIColor
    // An `NSUnderlineStyle`'s bits.
    var bits: Int

    /// The lengths of a line's dashes and gaps in turn, in units of its thickness to the pixel
    /// (TextContents/attributed_line_patterns); none for a solid line.
    var pattern: [CGFloat] {
        switch bits & ~NSUnderlineStyle.single.rawValue {
        case 0: []
        case NSUnderlineStyle.patternDot.rawValue: [3, 3]
        case NSUnderlineStyle.patternDash.rawValue: [10, 5]
        case NSUnderlineStyle.patternDashDot.rawValue: [10, 3, 3, 3]
        case NSUnderlineStyle.patternDashDotDot.rawValue: [10, 3, 3, 3, 3, 3]
        default: nashiUnimplemented("Text.LineStyle.init(nsUnderlineStyle:)")
        }
    }
}

/// A stretch of a text in one style.
private struct StyledRun {
    var string: String
    var font: UIFont
    var face: FontFace
    var color: UIColor
    var ownColor = false
    var paint: ForegroundPaint? = nil
    var link = false
    var background: UIColor? = nil
    var underline: TextLineDecoration? = nil
    var strikethrough: TextLineDecoration? = nil
    // Whether an attribute sets a line or a spacing of this run.
    var attributed = false
    // What each character adds to the line's length.
    var spacing: CGFloat = 0
    var baselineOffset: CGFloat = 0
    // The font's vertical metrics, or those it stands in for.
    var ascender: CGFloat
    var lineHeight: CGFloat
    var step: CGFloat

    /// Runs that shape as one, so that kerning joins across a change of color.
    func shapes(as other: StyledRun) -> Bool {
        font == other.font && face === other.face && spacing == other.spacing && baselineOffset == other.baselineOffset
            && ascender == other.ascender
    }

    var scale: CGFloat { font.pointSize / CGFloat(face.units) }
}

extension TextPart {
    @MainActor func styled(in environment: EnvironmentValues) -> StyledRun {
        let base = attributeFont ?? (font ?? environment.font) ?? (environment[ListHeaderKey.self] ? .headline : .body)
        let styling = styling.over(environment.textStyling)
        var resolved = styling.applied(to: base, weight: weight).resolved(environment.sizeCategory)
        // Code takes a fixed-width face; one that has it already keeps it. The system font's is its
        // monospaced design, another font's is Menlo.
        var menlo = false
        if code && !resolved.face.hasFixedLatinAdvance {
            menlo = !resolved.font.fontName.hasPrefix("NashiSystem")
            let monospaced = Font.system(size: resolved.font.pointSize, design: .monospaced)
            resolved = styling.applied(to: monospaced, weight: weight).resolved(environment.sizeCategory)
        }
        var shown: UIColor
        if let color {
            shown = environment.resolved(color.uiColor)
        } else if link && paint == nil {
            shown = environment.tintColor ?? environment.resolved(.systemBlue)
        } else {
            shown = environment.textMaskColor(own: paint)
        }
        var run = StyledRun(string: string, font: resolved.font, face: resolved.face, color: shown,
                            ascender: resolved.font.ascender, lineHeight: resolved.font.lineHeight, step: lineStep(resolved.font))
        run.ownColor = color != nil || link
        run.paint = paint
        run.link = link
        run.background = background.map { environment.resolved($0.uiColor) }
        // An attribute's line wins over the modifiers', whose innermost wins over the views'.
        func line(_ attribute: Text.LineStyle?, _ modifier: TextLineDecoration?) -> TextLineDecoration? {
            if let line = attribute?.decoration { return line }
            return modifier?.isActive == true ? modifier : nil
        }
        run.underline = line(underline, own.underline ?? environment.textUnderline)
        run.strikethrough = line(strikethrough, own.strikethrough ?? environment.textStrikethrough)
        run.attributed = underline != nil || strikethrough != nil || kern != nil || tracking != nil
        // Tracking replaces kerning where both are set, and an attribute wins over the same
        // modifier (attributed_spacing_against_modifiers).
        let kerning = own.kerning ?? environment.textKerning
        run.spacing = tracking ?? own.tracking ?? kern ?? (kerning.isFinite ? kerning : 0)
        run.baselineOffset = baselineOffset ?? own.baselineOffset ?? 0
        if menlo {
            let size = run.font.pointSize
            run.spacing += Menlo.advance * size - run.face.measure(" ", member: "Text glyph measurement").0 * run.scale
            run.ascender = Menlo.ascender * size
            run.lineHeight = (Menlo.ascender + Menlo.descender) * size
            run.step = run.lineHeight
        }
        guard run.spacing.isFinite, run.baselineOffset.isFinite else { nashiUnimplemented("Text with a non-finite kern or offset") }
        return run
    }
}

/// The part of `runs` in the UTF-8 range of their joined string.
private func slice(_ runs: [StyledRun], _ range: Range<Int>) -> [StyledRun] {
    var start = 0
    return runs.compactMap { run in
        let utf8 = run.string.utf8
        let end = start + utf8.count
        defer { start = end }
        let from = max(start, range.lowerBound), to = min(end, range.upperBound)
        guard from < to else { return nil }
        var part = run
        part.string = String(decoding: utf8.dropFirst(from - start).prefix(to - from), as: UTF8.self)
        return part
    }
}

// MARK: - Layout and drawing

/// How far a line reaches from `origin` after `runs`; tabs stop every 28 points.
@MainActor private func advance(_ runs: [StyledRun]) -> CGFloat {
    var length: CGFloat = 0
    var index = 0
    while index < runs.count {
        var shaped = runs[index]
        index += 1
        while index < runs.count, runs[index].shapes(as: shaped) {
            shaped.string += runs[index].string
            index += 1
        }
        for (tab, segment) in shaped.string.split(separator: "\t", omittingEmptySubsequences: false).enumerated() {
            if tab > 0 { length = (length / 28).rounded(.down) * 28 + 28 }
            guard let fallbacks = Text.runs(String(segment), font: shaped.font, face: shaped.face) else {
                nashiUnimplemented("Text glyph fallback")
            }
            for fallback in fallbacks {
                length += Text.advance(of: fallback, asked: shaped.face, font: shaped.font)
            }
            length += shaped.spacing * CGFloat(segment.count)
        }
    }
    return length
}

// What of a run decides where its lines break.
private struct StyledShaping: Hashable {
    var length: Int
    var font: UIFont
    var face: ObjectIdentifier
    var metrics: [UInt64]

    init(_ run: StyledRun) {
        length = run.string.utf8.count
        font = run.font
        face = ObjectIdentifier(run.face)
        metrics = [run.spacing, run.baselineOffset, run.ascender, nashiTrackedSize(run.font) ?? 0].map { Double($0).bitPattern }
    }
}

private struct StyledBreakKey: Hashable {
    var paragraph: String
    var shaping: [StyledShaping]
    var limit: CGFloat
}

// The runs keep the faces that the key names alive.
@MainActor private var styledBreaks = RecentValues<StyledBreakKey, (runs: [StyledRun], lengths: [Int])>()

private struct StyledLine {
    var runs: [StyledRun]
    var frame: CGRect
    var ascent: CGFloat
    // Where a background color lies: the line's edges before they are rounded to pixels.
    var area: (top: CGFloat, height: CGFloat)
}

private struct StyledLayout {
    var size: CGSize
    var lines: [StyledLine]
    /// Where the links lie, from the text's origin.
    var links: [CGRect] = []
}

/// What a run gives its layout.
private struct StyledRunKey: Hashable {
    let text: [UInt8]
    let set: TextFaceKey
    let numbers: [UInt64]
    let color: UIColor
    let background: UIColor?
    let underline: TextLineDecoration?
    let strikethrough: TextLineDecoration?
    let link: Bool

    @MainActor init(_ run: StyledRun) {
        text = Array(run.string.utf8)
        set = TextFaceKey(font: run.font, face: run.face)
        numbers = [run.spacing, run.baselineOffset, run.ascender, run.lineHeight, run.step].map { Double($0).bitPattern }
        (color, background, link) = (run.color, run.background, run.link)
        (underline, strikethrough) = (run.underline, run.strikethrough)
    }
}

/// Every input of `styledLayout`; the last run is the style of an empty text.
private struct StyledLayoutKey: Hashable {
    let text: TextLayoutKey
    let runs: [StyledRunKey]
}

/// Every input of `styledImage`: its layout's, where its rect lies against the part shown, and each
/// run's colors as they look where it is painted.
private struct StyledPictureKey: Hashable {
    let layout: StyledLayoutKey
    let numbers: [UInt64]
    let colors: [CGColor?]
}

@MainActor private enum StyledCache {
    static var layouts = TextStore<StyledLayoutKey, StyledLayout>(capacity: 1 << 20)
    static var pictures = TextStore<StyledPictureKey, UIImage?>(capacity: 1 << 26)
}

/// The layout of runs for one offer, worked out once for the same inputs.
@MainActor private func keptStyledLayout(_ runs: [StyledRun], empty: StyledRun, proposal: CGSize,
                                         alignment: TextAlignment, direction: LayoutDirection,
                                         modifiers: TextLayoutModifiers) -> (key: StyledLayoutKey, layout: StyledLayout) {
    let key = StyledLayoutKey(text: TextLayoutKey("", font: empty.font, face: empty.face, proposal: proposal,
                                                  alignment: alignment, direction: direction, modifiers: modifiers,
                                                  scale: UIScreen.main.scale),
                              runs: (runs + [empty]).map { StyledRunKey($0) })
    if let kept = StyledCache.layouts[key] { return (key, kept) }
    let made = styledLayout(runs, empty: empty, proposal: proposal, alignment: alignment, direction: direction,
                            modifiers: modifiers)
    StyledCache.layouts.keep(made, for: key, holding: runs.reduce(0) { $0 + $1.string.utf8.count + 1 })
    return (key, made)
}

/// `styledImage`, painted once for the same inputs.
@MainActor private func keptStyledImage(_ kept: (key: StyledLayoutKey, layout: StyledLayout), rect: CGRect,
                                        visible: CGRect, environment: EnvironmentValues) -> UIImage? {
    func painted() -> UIImage? { styledImage(kept.layout, rect: rect, visible: visible, environment: environment) }
    let scale = UIScreen.main.scale
    let pixels = visible.width * scale * visible.height * scale
    guard pixels.isFinite, pixels <= CGFloat(1 << 24) else { return painted() }
    let colors = kept.key.runs.flatMap { run in
        [run.color, run.background,
         run.underline?.color.map { environment.resolved($0.uiColor) },
         run.strikethrough?.color.map { environment.resolved($0.uiColor) }].map { $0?.cgColor }
    }
    let key = StyledPictureKey(layout: kept.key, numbers: TextPictureKey.placing(rect, visible: visible), colors: colors)
    if let image = StyledCache.pictures[key] { return image }
    nashiPaintCounts.add(.texts)
    let image = NashiCostParts.measure(.paintTexts) { painted() }
    StyledCache.pictures.keep(image, for: key, holding: Int(pixels.rounded(.up)) * 4)
    return image
}

@MainActor private func styledLayout(_ runs: [StyledRun], empty: StyledRun, proposal: CGSize,
                                     alignment: TextAlignment, direction: LayoutDirection,
                                     modifiers: TextLayoutModifiers) -> StyledLayout {
    let cost = NashiCostParts.begin(.textLayout)
    defer { NashiCostParts.end(cost) }
    let scale = UIScreen.main.scale
    func rounded(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
    let text = runs.map(\.string).joined()
    guard !text.isEmpty else { return StyledLayout(size: CGSize(width: 0, height: 14), lines: []) }
    let limit = proposal.width.isFinite ? max(0, proposal.width) : .greatestFiniteMagnitude
    func offset(_ index: String.Index) -> Int { text.utf8.distance(from: text.startIndex, to: index) }
    func pieces(_ line: Substring) -> [StyledRun] { slice(runs, offset(line.startIndex)..<offset(line.endIndex)) }
    // Each line with what follows it in its paragraph, which a cut line shows.
    var lines: [(shown: [StyledRun], rest: [StyledRun], style: StyledRun)] = []
    for paragraph in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
        // An empty line has the height of the style where it stands.
        let style = slice(runs, offset(paragraph.startIndex)..<offset(paragraph.startIndex) + 1).first ?? empty
        if paragraph.isEmpty || advance(pieces(paragraph)) <= limit {
            lines.append((pieces(paragraph), pieces(paragraph), style))
            continue
        }
        let shaping = pieces(paragraph).map { StyledShaping($0) }
        let key = StyledBreakKey(paragraph: String(paragraph), shaping: shaping, limit: limit)
        let lengths = styledBreaks[key]?.lengths
            ?? Text.wrapped(paragraph, limit: limit, width: { advance(pieces($0)) }).map(\.count)
        styledBreaks[key] = (pieces(paragraph), lengths)
        var start = paragraph.startIndex
        for length in lengths {
            let end = paragraph.index(start, offsetBy: length)
            lines.append((pieces(paragraph[start..<end]), pieces(paragraph[start...]), style))
            start = end
        }
    }
    func metrics(_ runs: [StyledRun], _ style: StyledRun) -> (ascent: CGFloat, height: CGFloat, leading: CGFloat) {
        let all = runs.isEmpty ? [style] : runs
        // A shifted run keeps room where it would stand unshifted (attributed_spacing_against_modifiers).
        let ascent = all.map { $0.ascender + max(0, $0.baselineOffset) }.max()!
        let descent = all.map { $0.lineHeight - $0.ascender - min(0, $0.baselineOffset) }.max()!
        let leading = all.map { $0.step - $0.lineHeight }.max()!
        return (ascent, ascent + descent, leading)
    }
    var placed: [(top: CGFloat, ascent: CGFloat, height: CGFloat)] = []
    var top: CGFloat = 0
    for line in lines {
        let (ascent, height, leading) = metrics(line.shown, line.style)
        if !placed.isEmpty, proposal.height.isFinite, top + height > proposal.height + 0.001 { break }
        if placed.count == modifiers.limited(lines.count) { break }
        placed.append((top, ascent, height))
        top += lineStep(lineHeight: height, leading: leading, spacing: modifiers.spacing)
    }
    if let floor = modifiers.lineFloor, floor > 1 { nashiUnimplemented("View.lineLimit(_:reservesSpace:) on a text of several styles") }
    var shown = lines.prefix(placed.count).map(\.shown)
    let truncated = placed.count < lines.count
    if truncated {
        if modifiers.scaleFactor < 1 { nashiUnimplemented("View.minimumScaleFactor(_:) on a text of several styles") }
        shown[placed.count - 1] = truncatedRuns(lines[placed.count - 1].rest, empty: lines[placed.count - 1].style,
                                                mode: modifiers.truncation, limit: limit)
    }
    let widths = shown.map { runs -> (full: CGFloat, visible: CGFloat) in
        (advance(runs), advance(trimmed(runs)))
    }
    let aligned = Text.alignedLineFrames(widths, lineHeight: 0, alignment: alignment, direction: direction)
    let result = shown.indices.map { index in
        StyledLine(runs: shown[index], frame: CGRect(x: aligned[index].minX, y: rounded(placed[index].top),
                                                     width: aligned[index].width, height: rounded(placed[index].height)),
                   ascent: placed[index].ascent, area: (placed[index].top, placed[index].height))
    }
    let width = Text.boundedWidth(result.map(\.frame), limit: limit)
    let height = placed.last.map { $0.top + $0.height } ?? 0
    var layout = StyledLayout(size: CGSize(width: limit == 0 ? 0 : rounded(width), height: rounded(height)), lines: result)
    layout.links = linkAreas(layout)
    return layout
}

/// `truncatedLine` over runs: the ellipsis takes the style of what it follows, or at the head
/// of what follows it.
@MainActor private func truncatedRuns(_ rest: [StyledRun], empty: StyledRun, mode: Text.TruncationMode,
                                      limit: CGFloat) -> [StyledRun] {
    let total = rest.reduce(0) { $0 + $1.string.count }
    func part(_ from: Int, _ to: Int) -> [StyledRun] {
        var start = 0
        return rest.compactMap { run in
            let count = run.string.count
            defer { start += count }
            let lower = max(0, from - start), upper = min(count, to - start)
            guard lower < upper else { return nil }
            var kept = run
            kept.string = String(run.string.dropFirst(lower).prefix(upper - lower))
            return kept
        }
    }
    func cut(front: Int, back: Int) -> [StyledRun] {
        let head = trimmed(part(0, front))
        var tail = part(total - back, total)
        while let first = tail.first, first.string.first?.isWhitespace != false {
            if first.string.isEmpty { tail.removeFirst() } else { tail[0].string.removeFirst() }
        }
        var mark = head.last ?? tail.first ?? empty
        mark.string = "\u{2026}"
        return head + [mark] + tail
    }
    if mode != .tail {
        let whole = trimmed(rest)
        if advance(whole) <= limit { return whole }
    }
    switch mode {
    case .tail:
        return cut(front: longest(total) { advance(cut(front: $0, back: 0)) <= limit }, back: 0)
    case .head:
        return cut(front: 0, back: longest(total) { advance(cut(front: 0, back: $0)) <= limit })
    case .middle:
        var mark = rest.first ?? empty
        mark.string = "\u{2026}"
        let half = (limit - advance([mark])) / 2
        let front = trimmed(part(0, longest(total) { advance(part(0, $0)) <= half })).reduce(0) { $0 + $1.string.count }
        return cut(front: front, back: longest(total - front) { advance(cut(front: front, back: $0)) <= limit })
    }
}

/// Where the links of a layout lie, from the text's origin.
@MainActor private func linkAreas(_ layout: StyledLayout) -> [CGRect] {
    layout.lines.flatMap { line in
        line.runs.indices.filter { line.runs[$0].link }.map { index in
            let from = advance(Array(line.runs[..<index])), to = advance(Array(line.runs[...index]))
            return CGRect(x: line.frame.minX + from, y: line.frame.minY, width: to - from, height: line.frame.height)
        }
    }
}

/// The runs without the white space they end in, which takes no line under or through it.
private func trimmed(_ runs: [StyledRun]) -> [StyledRun] {
    var runs = runs
    while let last = runs.last, last.string.last?.isWhitespace != false {
        if last.string.isEmpty { runs.removeLast() } else { runs[runs.count - 1].string.removeLast() }
    }
    return runs
}

@MainActor private func styledImage(_ layout: StyledLayout, rect: CGRect, visible: CGRect,
                                    environment: EnvironmentValues) -> UIImage? {
    guard !visible.isEmpty else { return nil }
    let scale = UIScreen.main.scale
    guard let width = Int(exactly: (visible.width * scale).rounded(.up)),
          let height = Int(exactly: (visible.height * scale).rounded(.up)),
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
    context.scaleBy(x: scale, y: scale)
    for line in layout.lines {
        let start = rect.minX - visible.minX + line.frame.minX
        // The context's y axis points up from the visible rect's bottom.
        let top = visible.height + (visible.minY - rect.minY) - line.frame.minY
        let baseline = top - line.ascent
        var spans: [(run: StyledRun, from: CGFloat, to: CGFloat)] = []
        for index in line.runs.indices {
            spans.append((line.runs[index], advance(Array(line.runs[..<index])), advance(Array(line.runs[...index]))))
        }
        for span in spans {
            guard let background = span.run.background else { continue }
            context.setFillColor(background.cgColor)
            context.fill(CGRect(x: start + span.from, y: visible.height + (visible.minY - rect.minY) - line.area.top - line.area.height,
                                width: span.to - span.from, height: line.area.height))
        }
        for (index, span) in spans.enumerated() {
            context.setFillColor(span.run.color.cgColor)
            drawGlyphs(context, span.run, after: Array(line.runs[..<index]), start: start, baseline: baseline + span.run.baselineOffset)
        }
        let visibleLength = advance(trimmed(line.runs))
        for span in spans {
            let length = min(span.to, visibleLength) - span.from
            guard length > 0 else { continue }
            let run = span.run
            guard run.underline != nil || run.strikethrough != nil else { continue }
            guard let position = run.face.underlinePosition, let units = run.face.underlineThickness else {
                nashiUnimplemented("Text.LineStyle for a font without underline metrics")
            }
            let thickness = units * run.scale
            func rule(_ decoration: TextLineDecoration?, top y: CGFloat) {
                guard let decoration else { return }
                context.setFillColor((decoration.color.map { environment.resolved($0.uiColor) } ?? run.color).cgColor)
                let bottom = y - thickness
                func fill(_ from: CGFloat, _ to: CGFloat) {
                    let low = max(from, span.from), high = min(to, span.from + length)
                    if low < high { context.fill(CGRect(x: start + low, y: bottom, width: high - low, height: thickness)) }
                }
                let dashes = decoration.pattern.dashes
                let unit = (thickness * scale).rounded() / scale
                guard !dashes.isEmpty, unit > 0 else {
                    fill(span.from, span.from + length)
                    return
                }
                // A pattern starts where its line does, and goes on across runs.
                var x = (span.from / (dashes.reduce(0, +) * unit)).rounded(.down) * dashes.reduce(0, +) * unit
                while x < span.from + length {
                    for (index, units) in dashes.enumerated() {
                        if index.isMultiple(of: 2) { fill(x, x + units * unit) }
                        x += units * unit
                    }
                }
            }
            let shifted = baseline + run.baselineOffset
            // An underline is centered its thickness below the font's offset and starts on a whole point
            // (TextContents/attributed_underline_line, attributed_line_patterns).
            let under = shifted - abs(position * run.scale) - thickness / 2
            // `shifted` and `under` count up from the image's bottom, so a whole point is counted from its top.
            rule(run.underline, top: visible.height - (visible.height - under).rounded(.up))
            rule(run.strikethrough, top: shifted + run.font.xHeight / 2 + thickness / 2)
        }
    }
    guard let image = context.makeImage() else { return nil }
    nashiTextPaintings += 1
    return UIImage(cgImage: image, scale: scale, orientation: .up)
}

@MainActor private func drawGlyphs(_ context: CGContext, _ run: StyledRun, after earlier: [StyledRun],
                                   start: CGFloat, baseline: CGFloat) {
    var drawn = earlier
    // Spaced characters are placed one at a time.
    let strings = run.spacing == 0 ? run.string.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
        : run.string.map(String.init)
    var piece = run
    for (index, string) in strings.enumerated() {
        if run.spacing == 0 && index > 0 {
            piece.string = "\t"
            drawn.append(piece)
        }
        guard string != "\t" else {
            piece.string = string
            drawn.append(piece)
            continue
        }
        var x = start + advance(drawn)
        guard let fallbacks = Text.runs(string, font: run.font, face: run.face) else { nashiUnimplemented("Text glyph fallback") }
        for fallback in fallbacks where !fallback.text.isEmpty {
            context.saveGState()
            context.translateBy(x: x, y: baseline)
            let ratio = run.font.pointSize / CGFloat(fallback.face.units)
            context.scaleBy(x: ratio, y: ratio)
            nashiFillGlyphOutlines(context, fallback.face.outlines(fallback.text))
            context.restoreGState()
            x += Text.advance(of: fallback, asked: run.face, font: run.font)
        }
        piece.string = string
        drawn.append(piece)
    }
}

extension Text {
    /// The characters, for a drawing that has one style: traps where a part has a style that the text
    /// as a whole has not.
    @MainActor internal func oneStyleContent(in environment: EnvironmentValues, api: String) -> String {
        guard let parts = styledParts(in: environment) else { return resolvedContent(in: environment) }
        var empty = TextPart(string: "")
        empty.take(self)
        let whole = empty.styled(in: environment)
        let differs = parts.filter { !$0.string.isEmpty }.map { $0.styled(in: environment) }.contains {
            !$0.shapes(as: whole) || $0.color != whole.color || $0.paint != whole.paint || $0.link || $0.background != nil
                || $0.underline != whole.underline || $0.strikethrough != whole.strikethrough || $0.baselineOffset != 0
        }
        if differs { nashiUnimplemented("\(api) with a text of several styles") }
        return parts.map(\.string).joined()
    }
}

extension ViewEngine {
    /// The layout of a text whose contents are not one plain string, nil for one that is.
    func styledTextLayout(_ text: Text, node: ViewNode, environment: EnvironmentValues) -> ViewLayout? {
        guard let parts = text.styledParts(in: environment) else { return nil }
        let interval = text.untilChange(in: environment, now: Date())
        if host != nil, let interval {
            let clock = node.updateValue as? TextClock ?? TextClock(node: node)
            node.updateValue = clock
            clock.arm(after: interval)
        }
        var runs = parts.map { $0.styled(in: environment) }.filter { !$0.string.isEmpty }
        var empty = TextPart(string: "")
        empty.take(text)
        let fallback = empty.styled(in: environment)
        let content = runs.map(\.string).joined()
        let alignment = environment.multilineTextAlignment, direction = environment.layoutDirection
        let first = runs.first ?? fallback
        // Parts that look the same are one string, laid out as a plain text with all its modifiers.
        let uniform = runs.allSatisfy {
            !$0.attributed && $0.background == nil && $0.baselineOffset == 0 && $0.shapes(as: first) && $0.color == first.color
                && $0.underline == first.underline && $0.strikethrough == first.strikethrough
        } && first.ascender == first.font.ascender
        var modifiers = TextLayoutModifiers(text, in: environment)
        if uniform {
            (modifiers.kerning, modifiers.underline, modifiers.strikethrough) = (first.spacing, first.underline, first.strikethrough)
        } else {
            for index in runs.indices { runs[index].string = modifiers.cased(runs[index].string) }
        }
        // Sizing, baselines, links and drawing ask for the same sizes.
        var made: [[CGFloat]: (key: StyledLayoutKey, layout: StyledLayout)] = [:]
        let styled = { (size: CGSize) in
            if let kept = made[layoutKey(size)] { return kept }
            let kept = keptStyledLayout(runs, empty: fallback, proposal: size, alignment: alignment, direction: direction, modifiers: modifiers)
            made[layoutKey(size)] = kept
            return kept
        }
        let sizing: (CGSize) -> CGSize = uniform
            ? { Text.measure(content, font: first.font, face: first.face, proposal: $0, alignment: alignment, direction: direction, modifiers: modifiers) }
            : { proposal in NashiCostParts.measure(.textMeasure) { styled(proposal).layout.size } }
        var layout = ViewLayout(count: 1, options: [PickerOption(title: content)], sizing: sizing,
                                rowIdentity: isBuildingList ? ObjectIdentifier(node) : nil,
                                textSpacing: TextSpacing(font: first.font, scale: UIScreen.main.scale), draw: { rect, proposal in
            guard !HiddenLayout.active, let host = self.host, let window = host.window else { return [:] }
            if !content.isEmpty { self.recordRowTextFrame?(rect) }
            self.accessibility.text(content, enabled: environment.isEnabled, changing: interval != nil, in: rect)
            // Opening a link needs `openURL`, which is not declared. A button takes the taps of its label.
            if environment.isEnabled && environment.buttonContent == nil && runs.contains(where: \.link) {
                for area in styled(rect.size).layout.links {
                    self.tapRegions.append(.init(node: ObjectIdentifier(node), rect: area.offsetBy(dx: rect.minX, dy: rect.minY), count: 1,
                                                 action: .gesture({ nashiUnimplemented("OpenURLAction.callAsFunction(_:)") }), masks: []))
                }
            }
            let visible = window.bounds.contains(rect) ? rect : rect.intersection(window.bounds)
            // Of a text that shows nothing, no paint is asked about.
            guard !visible.isEmpty, !uniform || !content.isEmpty else { return [:] }
            // Text in one color without lines under or through it is painted when a picture is read.
            if uniform && !modifiers.decorates && environment.foregroundGradient(own: text.foreground) == nil
                && !runs.contains(where: { environment.foregroundGradient(own: $0.paint) != nil }) {
                if let picture = Text.picture(content, font: first.font, face: first.face, rect: rect, visible: visible, color: first.color,
                                              environment: environment, proposal: proposal, modifiers: modifiers) {
                    self.drawPicture(picture, in: visible)
                }
                return [:]
            }
            // A gradient is painted over the whole text: over no part that has another paint or color.
            let whole = environment.foregroundGradient(own: text.foreground)
            if runs.contains(where: { environment.foregroundGradient(own: $0.paint) != nil || whole != nil })
                && runs.contains(where: { $0.paint?.over(environment.foregroundPaint) ?? environment.foregroundPaint
                    != text.foreground?.over(environment.foregroundPaint) ?? environment.foregroundPaint }) {
                nashiUnimplemented("Text.foregroundStyle(_:) with a gradient on part of a text")
            }
            if runs.contains(where: \.ownColor) && whole != nil {
                nashiUnimplemented("View.foregroundStyle(_:) with a gradient over colored text")
            }
            let painted = { @MainActor (image: UIImage?) -> UIImage? in
                image.flatMap { environment.paintedText($0, own: text.foreground, visible: visible, mapping: rect) }
            }
            if uniform {
                self.drawPicture(in: visible) {
                    painted(Text.image(content, font: first.font, face: first.face, rect: rect, visible: visible,
                                       color: first.color, environment: environment, proposal: proposal, modifiers: modifiers))
                }
            } else {
                let kept = styled(rect.size)
                self.drawPicture(in: visible) {
                    painted(keptStyledImage(kept, rect: rect, visible: visible, environment: environment))
                }
            }
            return [:]
        })
        layout.baselines = { size in
            guard !uniform else {
                return Text.baselines(content, font: first.font, face: first.face, proposal: size, alignment: alignment, direction: direction, modifiers: modifiers)
            }
            let lines = styled(size).layout.lines
            let scale = UIScreen.main.scale
            guard let top = lines.first, let bottom = lines.last else { return nil }
            return TextBaselines(first: (top.ascent * scale).rounded() / scale,
                                 last: bottom.frame.minY + (bottom.ascent * scale).rounded() / scale)
        }
        return layout
    }
}
