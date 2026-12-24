// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/TextContents.md: formatted values, dates with a style, attributed strings,
// texts inside texts, and the SwiftUI attribute scope.

import Foundation
import UIKit
internal import NashiRuntime

extension Text {
    public struct DateStyle: Codable, Equatable, Sendable {
        public static var time: DateStyle { nashiUnimplemented("Text.DateStyle.time") }
        public static var date: DateStyle { nashiUnimplemented("Text.DateStyle.date") }
        public static var relative: DateStyle { nashiUnimplemented("Text.DateStyle.relative") }
        public static var offset: DateStyle { nashiUnimplemented("Text.DateStyle.offset") }
        public static var timer: DateStyle { nashiUnimplemented("Text.DateStyle.timer") }
        public static func == (lhs: DateStyle, rhs: DateStyle) -> Bool { nashiUnimplemented("Text.DateStyle.==(_:_:)") }
        public init(from decoder: any Decoder) throws { nashiUnimplemented("Text.DateStyle.init(from:)") }
        public func encode(to encoder: any Encoder) throws { nashiUnimplemented("Text.DateStyle.encode(to:)") }
    }

    public struct LineStyle: Hashable, Sendable {
        public struct Pattern: Sendable {
            public static var solid: Pattern { nashiUnimplemented("Text.LineStyle.Pattern.solid") }
            public static var dot: Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dot") }
            public static var dash: Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dash") }
            public static var dashDot: Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dashDot") }
            public static var dashDotDot: Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dashDotDot") }
        }

        public init(pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) {
            nashiUnimplemented("Text.LineStyle.init(pattern:color:)")
        }

        public init?(nsUnderlineStyle: NSUnderlineStyle) {
            nashiUnimplemented("Text.LineStyle.init(nsUnderlineStyle:)")
        }

        public static var single: LineStyle { nashiUnimplemented("Text.LineStyle.single") }
        public static func == (lhs: LineStyle, rhs: LineStyle) -> Bool { nashiUnimplemented("Text.LineStyle.==(_:_:)") }
        public func hash(into hasher: inout Hasher) { nashiUnimplemented("Text.LineStyle.hash(into:)") }
    }

    public init<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == String {
        nashiUnimplemented("Text.init(_:format:)")
    }

    public init<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == AttributedString {
        nashiUnimplemented("Text.init(_:format:)")
    }

    public init(_ date: Date, style: Text.DateStyle) {
        nashiUnimplemented("Text.init(_:style:)")
    }

    // Disfavored so that a literal stays a localization key.
    @_disfavoredOverload public init(_ attributedContent: AttributedString) {
        nashiUnimplemented("Text.init(_:)")
    }

    public static func + (lhs: Text, rhs: Text) -> Text {
        nashiUnimplemented("Text.+(_:_:)")
    }

    public nonisolated func foregroundColor(_ color: Color?) -> Text {
        nashiUnimplemented("Text.foregroundColor(_:)")
    }
}

extension LocalizedStringKey.StringInterpolation {
    public mutating func appendInterpolation(_ text: Text) {
        nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:)")
    }

    public mutating func appendInterpolation(_ attributedString: AttributedString) {
        nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:)")
    }

    public mutating func appendInterpolation(_ attributedSubstring: AttributedSubstring) {
        nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:)")
    }

    public mutating func appendInterpolation<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == String {
        nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:format:)")
    }

    public mutating func appendInterpolation<F>(_ input: F.FormatInput, format: F) where F: FormatStyle, F.FormatInput: Equatable, F.FormatOutput == AttributedString {
        nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:format:)")
    }

    public mutating func appendInterpolation(_ date: Date, style: Text.DateStyle) {
        nashiUnimplemented("LocalizedStringKey.StringInterpolation.appendInterpolation(_:style:)")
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
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.FontAttribute.name") }
        }

        @frozen public enum ForegroundColorAttribute: AttributedStringKey {
            public typealias Value = Color
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.name") }
        }

        @frozen public enum BackgroundColorAttribute: AttributedStringKey {
            public typealias Value = Color
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.name") }
        }

        @frozen public enum StrikethroughStyleAttribute: AttributedStringKey {
            public typealias Value = Text.LineStyle
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.StrikethroughStyleAttribute.name") }
        }

        @frozen public enum UnderlineStyleAttribute: AttributedStringKey {
            public typealias Value = Text.LineStyle
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute.name") }
        }

        @frozen public enum KerningAttribute: AttributedStringKey {
            public typealias Value = CGFloat
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.KerningAttribute.name") }
        }

        @frozen public enum TrackingAttribute: AttributedStringKey {
            public typealias Value = CGFloat
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.TrackingAttribute.name") }
        }

        @frozen public enum BaselineOffsetAttribute: AttributedStringKey {
            public typealias Value = CGFloat
            public static var name: String { nashiUnimplemented("AttributeScopes.SwiftUIAttributes.BaselineOffsetAttribute.name") }
        }
    }

    public var swiftUI: SwiftUIAttributes.Type { nashiUnimplemented("AttributeScopes.swiftUI") }
}

extension AttributeDynamicLookup {
    public subscript<T: AttributedStringKey>(dynamicMember keyPath: KeyPath<AttributeScopes.SwiftUIAttributes, T>) -> T {
        nashiUnimplemented("AttributeDynamicLookup.subscript(dynamicMember:)")
    }
}
