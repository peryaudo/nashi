// SPDX-License-Identifier: Apache-2.0

// ScrollView, the lazy stacks and ScrollViewReader: docs/spec/SwiftUI/ScrollContainers.md.

import Foundation
internal import NashiRuntime

// An opaque result needs a return of its own type beside its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

@frozen public enum Axis: BitwiseCopyable, CaseIterable, CustomStringConvertible, Equatable, Hashable, RawRepresentable, Sendable {
    case horizontal, vertical

    public typealias RawValue = Int8
    public typealias AllCases = [Axis]
    public static var allCases: [Axis] { nashiUnimplemented("Axis.allCases") }
    public var rawValue: Int8 { nashiUnimplemented("Axis.rawValue") }
    public init?(rawValue: Int8) { nashiUnimplemented("Axis.init(rawValue:)") }
    public var description: String { nashiUnimplemented("Axis.description") }

    @frozen public struct Set: BitwiseCopyable, Equatable, OptionSet, Sendable {
        public let rawValue: Int8
        public init(rawValue: Int8) { nashiUnimplemented("Axis.Set.init(rawValue:)") }
        public static var horizontal: Axis.Set { nashiUnimplemented("Axis.Set.horizontal") }
        public static var vertical: Axis.Set { nashiUnimplemented("Axis.Set.vertical") }
    }
}

public nonisolated struct ScrollView<Content> where Content : View {
    public var content: Content
    public var axes: Axis.Set
    public var showsIndicators: Bool

    public nonisolated init(_ axes: Axis.Set = .vertical, @ViewBuilder content: () -> Content) {
        nashiUnimplemented("ScrollView.init(_:content:)")
    }

    public nonisolated init(_ axes: Axis.Set = .vertical, showsIndicators: Bool = true, @ViewBuilder content: () -> Content) {
        nashiUnimplemented("ScrollView.init(_:showsIndicators:content:)")
    }
}

extension ScrollView: View {
    public var body: some View { nashiUnimplemented("ScrollView.body", returning: EmptyView.self) }
}

public struct PinnedScrollableViews: Equatable, OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { nashiUnimplemented("PinnedScrollableViews.init(rawValue:)") }
    public static var sectionHeaders: PinnedScrollableViews { nashiUnimplemented("PinnedScrollableViews.sectionHeaders") }
    public static var sectionFooters: PinnedScrollableViews { nashiUnimplemented("PinnedScrollableViews.sectionFooters") }
}

public nonisolated struct LazyVStack<Content> where Content : View {
    public nonisolated init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        nashiUnimplemented("LazyVStack.init(alignment:spacing:pinnedViews:content:)")
    }
}

extension LazyVStack: View {
    public typealias Body = Never
}

public nonisolated struct LazyHStack<Content> where Content : View {
    public nonisolated init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        nashiUnimplemented("LazyHStack.init(alignment:spacing:pinnedViews:content:)")
    }
}

extension LazyHStack: View {
    public typealias Body = Never
}

@frozen public nonisolated struct ScrollViewReader<Content> where Content : View {
    public var content: (ScrollViewProxy) -> Content

    public nonisolated init(@ViewBuilder content: @escaping (ScrollViewProxy) -> Content) {
        nashiUnimplemented("ScrollViewReader.init(content:)")
    }
}

extension ScrollViewReader: View {
    public typealias Body = Never
}

public struct ScrollViewProxy {
    public func scrollTo<ID>(_ id: ID, anchor: UnitPoint? = nil) where ID : Hashable {
        nashiUnimplemented("ScrollViewProxy.scrollTo(_:anchor:)")
    }
}

public struct ScrollIndicatorVisibility: Equatable {
    public static var automatic: ScrollIndicatorVisibility { nashiUnimplemented("ScrollIndicatorVisibility.automatic") }
    public static var visible: ScrollIndicatorVisibility { nashiUnimplemented("ScrollIndicatorVisibility.visible") }
    public static var hidden: ScrollIndicatorVisibility { nashiUnimplemented("ScrollIndicatorVisibility.hidden") }
    public static var never: ScrollIndicatorVisibility { nashiUnimplemented("ScrollIndicatorVisibility.never") }
}

public extension View {
    nonisolated func scrollIndicators(_ visibility: ScrollIndicatorVisibility,
                                      axes: Axis.Set = [.vertical, .horizontal]) -> some View {
        nashiUnimplemented("View.scrollIndicators(_:axes:)", returning: Self.self)
    }
}

public extension Section {
    init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer)
    where Parent == EmptyView, Content : View, Footer : View {
        nashiUnimplemented("Section.init(content:footer:)")
    }

    init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Parent, @ViewBuilder footer: () -> Footer)
    where Parent : View, Content : View, Footer : View {
        nashiUnimplemented("Section.init(content:header:footer:)")
    }
}
