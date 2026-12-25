// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/Menus.md.

import Foundation
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public nonisolated struct Menu<Label, Content>: View where Label : View, Content : View {
    public nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) { nashiUnimplemented("Menu.init(content:label:)") }
    public nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label, primaryAction: @escaping () -> Void) { nashiUnimplemented("Menu.init(content:label:primaryAction:)") }
    public var body: some View { nashiUnimplemented("Menu.body", returning: EmptyView.self) }
}

public extension Menu where Label == Text {
    nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) { nashiUnimplemented("Menu.init(_:content:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, @ViewBuilder content: () -> Content) where S : StringProtocol { nashiUnimplemented("Menu.init(_:content:)") }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, @ViewBuilder content: () -> Content) { nashiUnimplemented("Menu.init(_:content:)") }
    nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) { nashiUnimplemented("Menu.init(_:content:primaryAction:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) where S : StringProtocol { nashiUnimplemented("Menu.init(_:content:primaryAction:)") }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) { nashiUnimplemented("Menu.init(_:content:primaryAction:)") }
}

public extension Menu where Label == SwiftUI.Label<Text, Image> {
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) { nashiUnimplemented("Menu.init(_:systemImage:content:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) where S : StringProtocol { nashiUnimplemented("Menu.init(_:systemImage:content:)") }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, @ViewBuilder content: () -> Content) { nashiUnimplemented("Menu.init(_:systemImage:content:)") }
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) { nashiUnimplemented("Menu.init(_:systemImage:content:primaryAction:)") }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) { nashiUnimplemented("Menu.init(_:systemImage:content:primaryAction:)") }
}

public extension View {
    nonisolated func contextMenu<MenuItems>(@ViewBuilder menuItems: () -> MenuItems) -> some View where MenuItems : View { nashiUnimplemented("View.contextMenu(menuItems:)", returning: Self.self) }
    nonisolated func contextMenu<M, P>(@ViewBuilder menuItems: () -> M, @ViewBuilder preview: () -> P) -> some View where M : View, P : View { nashiUnimplemented("View.contextMenu(menuItems:preview:)", returning: Self.self) }
}
