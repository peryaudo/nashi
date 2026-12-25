// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/Covers.md.

import Foundation
internal import NashiRuntime

public protocol CustomPresentationDetent {
    typealias Context = PresentationDetent.Context
    static func height(in context: Self.Context) -> CGFloat?
}

public struct PresentationDetent: Hashable, Sendable {
    @dynamicMemberLookup public struct Context {
        public var maxDetentValue: CGFloat { nashiUnimplemented("PresentationDetent.Context.maxDetentValue") }
        public subscript<T>(dynamicMember keyPath: KeyPath<EnvironmentValues, T>) -> T { nashiUnimplemented("PresentationDetent.Context.subscript(dynamicMember:)") }
    }

    public static var large: PresentationDetent { nashiUnimplemented("PresentationDetent.large") }
    public static var medium: PresentationDetent { nashiUnimplemented("PresentationDetent.medium") }
    public static func custom<D>(_ type: D.Type) -> PresentationDetent where D : CustomPresentationDetent { nashiUnimplemented("PresentationDetent.custom(_:)") }
    public static func fraction(_ fraction: CGFloat) -> PresentationDetent { nashiUnimplemented("PresentationDetent.fraction(_:)") }
    public static func height(_ height: CGFloat) -> PresentationDetent { nashiUnimplemented("PresentationDetent.height(_:)") }
}

public extension View {
    nonisolated func sheet<Item, Content>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View where Item : Identifiable, Content : View { nashiUnimplemented("View.sheet(item:onDismiss:content:)") }
    nonisolated func fullScreenCover<Item, Content>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View where Item : Identifiable, Content : View { nashiUnimplemented("View.fullScreenCover(item:onDismiss:content:)") }
    nonisolated func presentationDetents(_ detents: Set<PresentationDetent>) -> some View { nashiUnimplemented("View.presentationDetents(_:)") }
    nonisolated func presentationDetents(_ detents: Set<PresentationDetent>, selection: Binding<PresentationDetent>) -> some View { nashiUnimplemented("View.presentationDetents(_:selection:)") }
    nonisolated func presentationDragIndicator(_ visibility: Visibility) -> some View { nashiUnimplemented("View.presentationDragIndicator(_:)") }
    nonisolated func interactiveDismissDisabled(_ isDisabled: Bool = true) -> some View { nashiUnimplemented("View.interactiveDismissDisabled(_:)") }
}
