// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/CustomFonts.md.

internal import NashiRuntime

extension Font {
    public enum TextStyle: CaseIterable, Hashable, Sendable {
        case largeTitle
        case title
        case title2
        case title3
        case headline
        case subheadline
        case body
        case callout
        case footnote
        case caption
        case caption2
    }

    public static func custom(_ name: String, size: CGFloat) -> Font {
        nashiUnimplemented("Font.custom(_:size:)")
    }
    public static func custom(_ name: String, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        nashiUnimplemented("Font.custom(_:size:relativeTo:)")
    }
    public static func system(_ style: Font.TextStyle, design: Font.Design? = nil, weight: Font.Weight? = nil) -> Font {
        nashiUnimplemented("Font.system(_:design:weight:)")
    }
    public func italic() -> Font { nashiUnimplemented("Font.italic()") }
    public func monospacedDigit() -> Font { nashiUnimplemented("Font.monospacedDigit()") }
}

extension Text {
    public nonisolated func bold(_ isActive: Bool) -> Text { nashiUnimplemented("Text.bold(_:)") }
    public nonisolated func italic() -> Text { nashiUnimplemented("Text.italic()") }
    public nonisolated func italic(_ isActive: Bool) -> Text { nashiUnimplemented("Text.italic(_:)") }
    public nonisolated func monospacedDigit() -> Text { nashiUnimplemented("Text.monospacedDigit()") }
}

public extension View {
    nonisolated func bold(_ isActive: Bool = true) -> some View { nashiUnimplemented("View.bold(_:)") }
    nonisolated func italic(_ isActive: Bool = true) -> some View { nashiUnimplemented("View.italic(_:)") }
    nonisolated func monospacedDigit() -> some View { nashiUnimplemented("View.monospacedDigit()") }
}

extension VerticalAlignment {
    public static var firstTextBaseline: VerticalAlignment { nashiUnimplemented("VerticalAlignment.firstTextBaseline") }
    public static var lastTextBaseline: VerticalAlignment { nashiUnimplemented("VerticalAlignment.lastTextBaseline") }
}

extension Alignment {
    public static var leadingFirstTextBaseline: Alignment { nashiUnimplemented("Alignment.leadingFirstTextBaseline") }
    public static var centerFirstTextBaseline: Alignment { nashiUnimplemented("Alignment.centerFirstTextBaseline") }
    public static var trailingFirstTextBaseline: Alignment { nashiUnimplemented("Alignment.trailingFirstTextBaseline") }
    public static var leadingLastTextBaseline: Alignment { nashiUnimplemented("Alignment.leadingLastTextBaseline") }
    public static var centerLastTextBaseline: Alignment { nashiUnimplemented("Alignment.centerLastTextBaseline") }
    public static var trailingLastTextBaseline: Alignment { nashiUnimplemented("Alignment.trailingLastTextBaseline") }
}
