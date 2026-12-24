// SPDX-License-Identifier: Apache-2.0

// Declaration inventory: docs/spec/SwiftUI/ListStyling.md.

import CoreGraphics
import Foundation
internal import NashiRuntime

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public protocol DynamicViewContent<Data>: View {
    associatedtype Data: Collection
    var data: Data { get }
}

extension ForEach: DynamicViewContent where Content: View {}

extension ModifiedContent: DynamicViewContent where Content: DynamicViewContent, Modifier: ViewModifier {
    public var data: Content.Data { nashiUnimplemented("ModifiedContent.data") }
}

extension DynamicViewContent {
    public nonisolated func onDelete(perform action: ((IndexSet) -> Void)?) -> some DynamicViewContent { return nashiUnimplemented("DynamicViewContent.onDelete(perform:)", returning: Self.self) }
    public nonisolated func onMove(perform action: ((IndexSet, Int) -> Void)?) -> some DynamicViewContent { return nashiUnimplemented("DynamicViewContent.onMove(perform:)", returning: Self.self) }
}

extension Section {
    public init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) where Parent == EmptyView, Content : View, Footer : View { nashiUnimplemented("Section.init(content:footer:)") }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Parent, @ViewBuilder footer: () -> Footer) where Parent : View, Content : View, Footer : View { nashiUnimplemented("Section.init(content:header:footer:)") }
    public init(header: Parent, footer: Footer, @ViewBuilder content: () -> Content) where Parent : View, Content : View, Footer : View { nashiUnimplemented("Section.init(header:footer:content:)") }
    public init(footer: Footer, @ViewBuilder content: () -> Content) where Parent == EmptyView, Content : View, Footer : View { nashiUnimplemented("Section.init(footer:content:)") }
}

@frozen public enum VerticalEdge: BitwiseCopyable, Equatable, Hashable, Sendable, CaseIterable, RawRepresentable, Codable {
    case top, bottom

    public typealias RawValue = Int8
    public var rawValue: Int8 { nashiUnimplemented("VerticalEdge.rawValue") }
    public init?(rawValue: Int8) { nashiUnimplemented("VerticalEdge.init(rawValue:)") }

    @frozen public struct Set: BitwiseCopyable, Equatable, Sendable, OptionSet {
        public typealias RawValue = Int8
        public var rawValue: Int8 { nashiUnimplemented("VerticalEdge.Set.rawValue") }
        public init(rawValue: Int8) { nashiUnimplemented("VerticalEdge.Set.init(rawValue:)") }
        public init(_ e: VerticalEdge) { nashiUnimplemented("VerticalEdge.Set.init(_:)") }
        public static var top: VerticalEdge.Set { nashiUnimplemented("VerticalEdge.Set.top") }
        public static var bottom: VerticalEdge.Set { nashiUnimplemented("VerticalEdge.Set.bottom") }
        public static var all: VerticalEdge.Set { nashiUnimplemented("VerticalEdge.Set.all") }
    }
}

public struct ContentMarginPlacement {
    public static var automatic: ContentMarginPlacement { nashiUnimplemented("ContentMarginPlacement.automatic") }
    public static var scrollContent: ContentMarginPlacement { nashiUnimplemented("ContentMarginPlacement.scrollContent") }
    public static var scrollIndicators: ContentMarginPlacement { nashiUnimplemented("ContentMarginPlacement.scrollIndicators") }
}

extension View {
    public nonisolated func listRowInsets(_ insets: EdgeInsets?) -> some View { return nashiUnimplemented("View.listRowInsets(_:)", returning: Self.self) }
    public nonisolated func listRowInsets(_ edges: Edge.Set = .all, _ length: CGFloat?) -> some View { return nashiUnimplemented("View.listRowInsets(_:_:)", returning: Self.self) }
    public nonisolated func listRowBackground<V>(_ view: V?) -> some View where V : View { return nashiUnimplemented("View.listRowBackground(_:)", returning: Self.self) }
    public nonisolated func listRowSeparator(_ visibility: Visibility, edges: VerticalEdge.Set = .all) -> some View { return nashiUnimplemented("View.listRowSeparator(_:edges:)", returning: Self.self) }
    public nonisolated func listRowSeparatorTint(_ color: Color?, edges: VerticalEdge.Set = .all) -> some View { return nashiUnimplemented("View.listRowSeparatorTint(_:edges:)", returning: Self.self) }
    public nonisolated func scrollContentBackground(_ visibility: Visibility) -> some View { return nashiUnimplemented("View.scrollContentBackground(_:)", returning: Self.self) }
    public nonisolated func contentMargins(_ length: CGFloat, for placement: ContentMarginPlacement = .automatic) -> some View { return nashiUnimplemented("View.contentMargins(_:for:)", returning: Self.self) }
    public nonisolated func contentMargins(_ edges: Edge.Set = .all, _ insets: EdgeInsets, for placement: ContentMarginPlacement = .automatic) -> some View { return nashiUnimplemented("View.contentMargins(_:_:for:)", returning: Self.self) }
    public nonisolated func contentMargins(_ edges: Edge.Set = .all, _ length: CGFloat?, for placement: ContentMarginPlacement = .automatic) -> some View { return nashiUnimplemented("View.contentMargins(_:_:for:)", returning: Self.self) }
}

public struct DefaultListStyle: ListStyle {
    public init() { nashiUnimplemented("DefaultListStyle.init()") }
}

public struct InsetListStyle: ListStyle {
    public init() { nashiUnimplemented("InsetListStyle.init()") }
}

public struct SidebarListStyle: ListStyle {
    public init() { nashiUnimplemented("SidebarListStyle.init()") }
}

extension ListStyle where Self == DefaultListStyle {
    public static var automatic: DefaultListStyle { nashiUnimplemented("ListStyle.automatic") }
}

extension ListStyle where Self == InsetListStyle {
    public static var inset: InsetListStyle { nashiUnimplemented("ListStyle.inset") }
}

extension ListStyle where Self == SidebarListStyle {
    public static var sidebar: SidebarListStyle { nashiUnimplemented("ListStyle.sidebar") }
}

extension MutableCollection {
    public mutating func move(fromOffsets source: IndexSet, toOffset destination: Int) { nashiUnimplemented("MutableCollection.move(fromOffsets:toOffset:)") }
}

extension RangeReplaceableCollection {
    public mutating func remove(atOffsets offsets: IndexSet) { nashiUnimplemented("RangeReplaceableCollection.remove(atOffsets:)") }
}
