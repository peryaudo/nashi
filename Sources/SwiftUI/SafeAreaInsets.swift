// SPDX-License-Identifier: Apache-2.0

// Content inset into the safe area and added safe-area padding: docs/spec/SwiftUI/SafeAreaInsets.md.

import UIKit
internal import NashiRuntime

// MARK: - Edges

@frozen public enum HorizontalEdge: Int8, BitwiseCopyable, Equatable, Hashable, Sendable, CaseIterable, Codable {
    case leading, trailing

    @frozen public struct Set: BitwiseCopyable, Equatable, Sendable, OptionSet {
        public typealias RawValue = Int8
        public let rawValue: Int8
        public init(rawValue: Int8) { nashiUnimplemented("HorizontalEdge.Set.init(rawValue:)") }
        public init(_ edge: HorizontalEdge) { nashiUnimplemented("HorizontalEdge.Set.init(_:)") }
        public static var leading: HorizontalEdge.Set { nashiUnimplemented("HorizontalEdge.Set.leading") }
        public static var trailing: HorizontalEdge.Set { nashiUnimplemented("HorizontalEdge.Set.trailing") }
        public static var all: HorizontalEdge.Set { nashiUnimplemented("HorizontalEdge.Set.all") }
    }
}

// MARK: - Modifiers

public extension View {
    nonisolated func safeAreaInset<V>(edge: VerticalEdge, alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> some View where V : View { return nashiUnimplemented("View.safeAreaInset(edge:alignment:spacing:content:)", returning: Self.self) }
    nonisolated func safeAreaInset<V>(edge: HorizontalEdge, alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> some View where V : View { return nashiUnimplemented("View.safeAreaInset(edge:alignment:spacing:content:)", returning: Self.self) }
    nonisolated func safeAreaPadding(_ insets: EdgeInsets) -> some View { return nashiUnimplemented("View.safeAreaPadding(_:)", returning: Self.self) }
    nonisolated func safeAreaPadding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View { return nashiUnimplemented("View.safeAreaPadding(_:_:)", returning: Self.self) }
    nonisolated func safeAreaPadding(_ length: CGFloat) -> some View { return nashiUnimplemented("View.safeAreaPadding(_:)", returning: Self.self) }
}

/// The trap of a member whose result type is opaque.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
    file: String = #fileID, line: UInt = #line) -> Result {
    nashiUnimplemented(api, file: file, line: line) as Never
}
