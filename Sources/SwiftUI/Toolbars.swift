// SPDX-License-Identifier: Apache-2.0

// Toolbars, their placements and the title display mode: docs/spec/SwiftUI/Toolbars.md.

internal import NashiRuntime

// An opaque result needs a return of its own type beside its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

extension ToolbarItemPlacement {
    public static var principal: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.principal") }
    public static var status: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.status") }
    public static var primaryAction: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.primaryAction") }
    public static var secondaryAction: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.secondaryAction") }
    public static var confirmationAction: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.confirmationAction") }
    public static var cancellationAction: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.cancellationAction") }
    public static var destructiveAction: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.destructiveAction") }
    public static var navigation: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.navigation") }
    public static var topBarLeading: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.topBarLeading") }
    public static var topBarTrailing: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.topBarTrailing") }
    public static var bottomBar: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.bottomBar") }
    public static var keyboard: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.keyboard") }
    public static var navigationBarLeading: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.navigationBarLeading") }
    public static var navigationBarTrailing: ToolbarItemPlacement { nashiUnimplemented("ToolbarItemPlacement.navigationBarTrailing") }
}

public nonisolated struct ToolbarItemGroup<Content> where Content : View {
    internal let content: Content
    public nonisolated init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) {
        nashiUnimplemented("ToolbarItemGroup.init(placement:content:)")
    }
}

extension ToolbarItemGroup: ToolbarContent {}

extension Optional: ToolbarContent where Wrapped: ToolbarContent {}

extension ToolbarContentBuilder {
    public static func buildBlock<C0, C1>(_ c0: C0, _ c1: C1) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2>(_ c0: C0, _ c1: C1, _ c2: C2) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3, C4>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent, C7 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent, C7 : ToolbarContent, C8 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:_:_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8, C9>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent, C7 : ToolbarContent, C8 : ToolbarContent, C9 : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildBlock(_:_:_:_:_:_:_:_:_:_:)", returning: ToolbarItemGroup<EmptyView>.self)
    }
    public static func buildIf<Content>(_ content: Content?) -> Content? where Content : ToolbarContent {
        nashiUnimplemented("ToolbarContentBuilder.buildIf(_:)")
    }
}

public struct ToolbarPlacement {
    public static var automatic: ToolbarPlacement { nashiUnimplemented("ToolbarPlacement.automatic") }
    public static var navigationBar: ToolbarPlacement { nashiUnimplemented("ToolbarPlacement.navigationBar") }
    public static var tabBar: ToolbarPlacement { nashiUnimplemented("ToolbarPlacement.tabBar") }
    public static var bottomBar: ToolbarPlacement { nashiUnimplemented("ToolbarPlacement.bottomBar") }
}

public struct NavigationBarItem: Sendable {
    public enum TitleDisplayMode: Sendable {
        case automatic
        case inline
        case large
    }
}

extension View {
    public nonisolated func toolbar<Content>(@ViewBuilder content: () -> Content) -> some View where Content : View {
        nashiUnimplemented("View.toolbar(content:)", returning: EmptyView.self)
    }

    public nonisolated func toolbar(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {
        nashiUnimplemented("View.toolbar(_:for:)", returning: EmptyView.self)
    }

    public nonisolated func toolbarBackground<S>(_ style: S, for bars: ToolbarPlacement...) -> some View where S : ShapeStyle {
        nashiUnimplemented("View.toolbarBackground(_:for:)", returning: EmptyView.self)
    }

    public nonisolated func toolbarBackground(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {
        nashiUnimplemented("View.toolbarBackground(_:for:)", returning: EmptyView.self)
    }

    public nonisolated func navigationBarTitleDisplayMode(_ displayMode: NavigationBarItem.TitleDisplayMode) -> some View {
        nashiUnimplemented("View.navigationBarTitleDisplayMode(_:)", returning: EmptyView.self)
    }
}
