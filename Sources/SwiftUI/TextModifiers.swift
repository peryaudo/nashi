// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
internal import NashiRuntime

// The modifiers of docs/spec/SwiftUI/TextModifiers.md.

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public extension View {
    nonisolated func lineLimit(_ number: Int?) -> some View {
        nashiUnimplemented("View.lineLimit(_:)", returning: EmptyView.self)
    }
    nonisolated func lineLimit(_ limit: PartialRangeFrom<Int>) -> some View {
        nashiUnimplemented("View.lineLimit(_:)", returning: EmptyView.self)
    }
    nonisolated func lineLimit(_ limit: PartialRangeThrough<Int>) -> some View {
        nashiUnimplemented("View.lineLimit(_:)", returning: EmptyView.self)
    }
    nonisolated func lineLimit(_ limit: ClosedRange<Int>) -> some View {
        nashiUnimplemented("View.lineLimit(_:)", returning: EmptyView.self)
    }
    nonisolated func lineLimit(_ limit: Int, reservesSpace: Bool) -> some View {
        nashiUnimplemented("View.lineLimit(_:reservesSpace:)", returning: EmptyView.self)
    }
    nonisolated func lineSpacing(_ lineSpacing: CGFloat) -> some View {
        nashiUnimplemented("View.lineSpacing(_:)", returning: EmptyView.self)
    }
    nonisolated func minimumScaleFactor(_ factor: CGFloat) -> some View {
        nashiUnimplemented("View.minimumScaleFactor(_:)", returning: EmptyView.self)
    }
    nonisolated func truncationMode(_ mode: Text.TruncationMode) -> some View {
        nashiUnimplemented("View.truncationMode(_:)", returning: EmptyView.self)
    }
    nonisolated func fixedSize() -> some View {
        nashiUnimplemented("View.fixedSize()", returning: EmptyView.self)
    }
    nonisolated func fixedSize(horizontal: Bool, vertical: Bool) -> some View {
        nashiUnimplemented("View.fixedSize(horizontal:vertical:)", returning: EmptyView.self)
    }
    nonisolated func textCase(_ textCase: Text.Case?) -> some View {
        nashiUnimplemented("View.textCase(_:)", returning: EmptyView.self)
    }
    nonisolated func kerning(_ kerning: CGFloat) -> some View {
        nashiUnimplemented("View.kerning(_:)", returning: EmptyView.self)
    }
    nonisolated func underline(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) -> some View {
        nashiUnimplemented("View.underline(_:pattern:color:)", returning: EmptyView.self)
    }
    nonisolated func strikethrough(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) -> some View {
        nashiUnimplemented("View.strikethrough(_:pattern:color:)", returning: EmptyView.self)
    }
    nonisolated func textSelection<S: TextSelectability>(_ selectability: S) -> some View {
        nashiUnimplemented("View.textSelection(_:)", returning: EmptyView.self)
    }
}

extension Text {
    public nonisolated func kerning(_ kerning: CGFloat) -> Text {
        nashiUnimplemented("Text.kerning(_:)")
    }
    public nonisolated func underline(_ isActive: Bool = true, color: Color? = nil) -> Text {
        nashiUnimplemented("Text.underline(_:color:)")
    }
    public nonisolated func underline(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern, color: Color? = nil) -> Text {
        nashiUnimplemented("Text.underline(_:pattern:color:)")
    }
    public nonisolated func strikethrough(_ isActive: Bool = true, color: Color? = nil) -> Text {
        nashiUnimplemented("Text.strikethrough(_:color:)")
    }
    public nonisolated func strikethrough(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern, color: Color? = nil) -> Text {
        nashiUnimplemented("Text.strikethrough(_:pattern:color:)")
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
            public static var solid: Text.LineStyle.Pattern { nashiUnimplemented("Text.LineStyle.Pattern.solid") }
            public static var dot: Text.LineStyle.Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dot") }
            public static var dash: Text.LineStyle.Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dash") }
            public static var dashDot: Text.LineStyle.Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dashDot") }
            public static var dashDotDot: Text.LineStyle.Pattern { nashiUnimplemented("Text.LineStyle.Pattern.dashDotDot") }
        }
    }
}

extension EnvironmentValues {
    public var lineLimit: Int? {
        get { nashiUnimplemented("EnvironmentValues.lineLimit") }
        set { nashiUnimplemented("EnvironmentValues.lineLimit") }
    }
    public var lineSpacing: CGFloat {
        get { nashiUnimplemented("EnvironmentValues.lineSpacing") }
        set { nashiUnimplemented("EnvironmentValues.lineSpacing") }
    }
    public var minimumScaleFactor: CGFloat {
        get { nashiUnimplemented("EnvironmentValues.minimumScaleFactor") }
        set { nashiUnimplemented("EnvironmentValues.minimumScaleFactor") }
    }
    public var truncationMode: Text.TruncationMode {
        get { nashiUnimplemented("EnvironmentValues.truncationMode") }
        set { nashiUnimplemented("EnvironmentValues.truncationMode") }
    }
    public var textCase: Text.Case? {
        get { nashiUnimplemented("EnvironmentValues.textCase") }
        set { nashiUnimplemented("EnvironmentValues.textCase") }
    }
}

public protocol TextSelectability {
    static var allowsSelection: Bool { get }
}

public struct EnabledTextSelectability: TextSelectability {
    public static var allowsSelection: Bool { nashiUnimplemented("EnabledTextSelectability.allowsSelection") }
}

public struct DisabledTextSelectability: TextSelectability {
    public static var allowsSelection: Bool { nashiUnimplemented("DisabledTextSelectability.allowsSelection") }
}

public extension TextSelectability where Self == EnabledTextSelectability {
    static var enabled: EnabledTextSelectability { nashiUnimplemented("TextSelectability.enabled") }
}

public extension TextSelectability where Self == DisabledTextSelectability {
    static var disabled: DisabledTextSelectability { nashiUnimplemented("TextSelectability.disabled") }
}
