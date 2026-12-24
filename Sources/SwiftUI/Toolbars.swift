// SPDX-License-Identifier: Apache-2.0

// Toolbars, their placements and the title display mode: docs/spec/SwiftUI/Toolbars.md.

internal import NashiRuntime

@MainActor @preconcurrency public protocol ToolbarContent {
    associatedtype Body : ToolbarContent
    @ToolbarContentBuilder @MainActor @preconcurrency var body: Self.Body { get }
}

public extension ToolbarContent where Body == Never {
    var body: Never { nashiUnimplemented("ToolbarContent.body") }
}

public nonisolated struct ToolbarItem<ID, Content> where Content : View {
    internal let placement: ToolbarItemPlacement
    internal let content: Content
    public nonisolated init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) where ID == Void {
        self.placement = placement
        self.content = content()
    }
}

extension ToolbarItem: ToolbarContent {}

extension ToolbarItem: Identifiable where ID: Hashable {
    public var id: ID { nashiUnimplemented("ToolbarItem.id") }
}

public struct ToolbarItemPlacement {
    internal enum Kind {
        case automatic, principal, status, primaryAction, secondaryAction, confirmationAction, cancellationAction
        case destructiveAction, navigation, topBarLeading, topBarTrailing, bottomBar, keyboard
    }
    internal let kind: Kind

    public static var automatic: ToolbarItemPlacement { ToolbarItemPlacement(kind: .automatic) }
    public static var principal: ToolbarItemPlacement { ToolbarItemPlacement(kind: .principal) }
    public static var status: ToolbarItemPlacement { ToolbarItemPlacement(kind: .status) }
    public static var primaryAction: ToolbarItemPlacement { ToolbarItemPlacement(kind: .primaryAction) }
    public static var secondaryAction: ToolbarItemPlacement { ToolbarItemPlacement(kind: .secondaryAction) }
    public static var confirmationAction: ToolbarItemPlacement { ToolbarItemPlacement(kind: .confirmationAction) }
    public static var cancellationAction: ToolbarItemPlacement { ToolbarItemPlacement(kind: .cancellationAction) }
    public static var destructiveAction: ToolbarItemPlacement { ToolbarItemPlacement(kind: .destructiveAction) }
    public static var navigation: ToolbarItemPlacement { ToolbarItemPlacement(kind: .navigation) }
    public static var topBarLeading: ToolbarItemPlacement { ToolbarItemPlacement(kind: .topBarLeading) }
    public static var topBarTrailing: ToolbarItemPlacement { ToolbarItemPlacement(kind: .topBarTrailing) }
    public static var bottomBar: ToolbarItemPlacement { ToolbarItemPlacement(kind: .bottomBar) }
    public static var keyboard: ToolbarItemPlacement { ToolbarItemPlacement(kind: .keyboard) }
    public static var navigationBarLeading: ToolbarItemPlacement { ToolbarItemPlacement(kind: .topBarLeading) }
    public static var navigationBarTrailing: ToolbarItemPlacement { ToolbarItemPlacement(kind: .topBarTrailing) }
}

public nonisolated struct ToolbarItemGroup<Content> where Content : View {
    internal let placement: ToolbarItemPlacement
    internal let content: Content
    public nonisolated init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) {
        self.placement = placement
        self.content = content()
    }
}

extension ToolbarItemGroup: ToolbarContent {}
extension Group: ToolbarContent where Content: ToolbarContent {}
extension Optional: ToolbarContent where Wrapped: ToolbarContent {}

// The parts of a builder's block of two or more, in their order.
private nonisolated struct ToolbarContentBlock: ToolbarContent {
    let parts: [any ToolbarContent]
}

// The views of `toolbar(content:)` with views, each an item in the default placement.
private nonisolated struct ToolbarViewsContent<Content: View>: ToolbarContent {
    let content: Content
}

/// One view of a toolbar with the place its declaration gives it.
@MainActor internal struct ToolbarEntry {
    let placement: ToolbarItemPlacement.Kind
    // Which part of the content this view comes from, stable while an `if` beside it changes.
    let path: [AnyHashable]
    let view: any View
}

@MainActor private protocol ToolbarContentSource {
    func read(into entries: inout [ToolbarEntry], path: [AnyHashable])
}

@MainActor internal func toolbarEntries(of content: any ToolbarContent, path: [AnyHashable] = []) -> [ToolbarEntry] {
    var entries: [ToolbarEntry] = []
    readToolbar(content, into: &entries, path: path)
    return entries
}

@MainActor private func readToolbar(_ content: any ToolbarContent, into entries: inout [ToolbarEntry], path: [AnyHashable]) {
    // A content type of the app's own, with a body, is not read.
    guard let source = content as? any ToolbarContentSource else { nashiUnimplemented("ToolbarContent.body") }
    source.read(into: &entries, path: path)
}

// Each view of a group or of a list of views is an item of its own.
@MainActor private func readViews(_ view: any View, placement: ToolbarItemPlacement.Kind,
                                  into entries: inout [ToolbarEntry], path: [AnyHashable]) {
    if view is EmptyView { return }
    if let container = view as? any ContainerView {
        for child in container.children() {
            readViews(child.view, placement: placement, into: &entries, path: path + [child.key])
        }
    } else {
        entries.append(ToolbarEntry(placement: placement, path: path, view: view))
    }
}

extension ToolbarItem: ToolbarContentSource {
    @MainActor fileprivate func read(into entries: inout [ToolbarEntry], path: [AnyHashable]) {
        entries.append(ToolbarEntry(placement: placement.kind, path: path, view: content))
    }
}

extension ToolbarItemGroup: ToolbarContentSource {
    @MainActor fileprivate func read(into entries: inout [ToolbarEntry], path: [AnyHashable]) {
        readViews(content, placement: placement.kind, into: &entries, path: path)
    }
}

extension ToolbarViewsContent: ToolbarContentSource {
    @MainActor func read(into entries: inout [ToolbarEntry], path: [AnyHashable]) {
        readViews(content, placement: .automatic, into: &entries, path: path)
    }
}

extension ToolbarContentBlock: ToolbarContentSource {
    @MainActor func read(into entries: inout [ToolbarEntry], path: [AnyHashable]) {
        for (index, part) in parts.enumerated() { readToolbar(part, into: &entries, path: path + [index]) }
    }
}

extension Group: ToolbarContentSource where Content: ToolbarContent {
    @MainActor fileprivate func read(into entries: inout [ToolbarEntry], path: [AnyHashable]) {
        readToolbar(content, into: &entries, path: path)
    }
}

extension Optional: ToolbarContentSource where Wrapped: ToolbarContent {
    @MainActor fileprivate func read(into entries: inout [ToolbarEntry], path: [AnyHashable]) {
        if let self { readToolbar(self, into: &entries, path: path) }
    }
}

@resultBuilder public struct ToolbarContentBuilder {
    public static func buildBlock<Content>(_ content: Content) -> some ToolbarContent where Content : ToolbarContent { content }
    public static func buildExpression<Content>(_ content: Content) -> Content where Content : ToolbarContent { content }
}

extension ToolbarContentBuilder {
    public static func buildBlock<C0, C1>(_ c0: C0, _ c1: C1) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1])
    }
    public static func buildBlock<C0, C1, C2>(_ c0: C0, _ c1: C1, _ c2: C2) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2])
    }
    public static func buildBlock<C0, C1, C2, C3>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3])
    }
    public static func buildBlock<C0, C1, C2, C3, C4>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3, c4])
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3, c4, c5])
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3, c4, c5, c6])
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent, C7 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3, c4, c5, c6, c7])
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent, C7 : ToolbarContent, C8 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3, c4, c5, c6, c7, c8])
    }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8, C9>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> some ToolbarContent where C0 : ToolbarContent, C1 : ToolbarContent, C2 : ToolbarContent, C3 : ToolbarContent, C4 : ToolbarContent, C5 : ToolbarContent, C6 : ToolbarContent, C7 : ToolbarContent, C8 : ToolbarContent, C9 : ToolbarContent {
        ToolbarContentBlock(parts: [c0, c1, c2, c3, c4, c5, c6, c7, c8, c9])
    }
    public static func buildIf<Content>(_ content: Content?) -> Content? where Content : ToolbarContent { content }
}

public struct ToolbarPlacement: Sendable {
    internal enum Bar { case navigation, tab, bottom }
    internal let bar: Bar

    public static var automatic: ToolbarPlacement { ToolbarPlacement(bar: .navigation) }
    public static var navigationBar: ToolbarPlacement { ToolbarPlacement(bar: .navigation) }
    public static var tabBar: ToolbarPlacement { ToolbarPlacement(bar: .tab) }
    public static var bottomBar: ToolbarPlacement { ToolbarPlacement(bar: .bottom) }
}

public struct NavigationBarItem: Sendable {
    public enum TitleDisplayMode: Sendable {
        case automatic
        case inline
        case large
    }
}

/// What the modifiers of one screen, or of one tab's content, ask of the bars around it. The
/// modifier that stands farthest out is read first and keeps its word.
@MainActor internal final class ToolbarScope {
    var visibility: [ToolbarPlacement.Bar: Visibility] = [:]
    var backgroundVisibility: [ToolbarPlacement.Bar: Visibility] = [:]
    var backgroundStyle: [ToolbarPlacement.Bar: any ShapeStyle] = [:]
    var titleMode: NavigationBarItem.TitleDisplayMode?

    func hides(_ bar: ToolbarPlacement.Bar) -> Bool { visibility[bar] == .hidden }
}

internal nonisolated enum ToolbarPreference {
    case visibility(Visibility, [ToolbarPlacement])
    case backgroundStyle(any ShapeStyle, [ToolbarPlacement])
    case backgroundVisibility(Visibility, [ToolbarPlacement])
    case titleMode(NavigationBarItem.TitleDisplayMode)

    @MainActor func apply(to scope: ToolbarScope) {
        // A call that names no bar is about the default one.
        func bars(_ placements: [ToolbarPlacement]) -> [ToolbarPlacement.Bar] {
            placements.isEmpty ? [ToolbarPlacement.automatic.bar] : placements.map(\.bar)
        }
        switch self {
        case .visibility(let value, let placements):
            guard value != .automatic else { return }
            for bar in bars(placements) where scope.visibility[bar] == nil { scope.visibility[bar] = value }
        case .backgroundStyle(let style, let placements):
            for bar in bars(placements) where scope.backgroundStyle[bar] == nil { scope.backgroundStyle[bar] = style }
        case .backgroundVisibility(let value, let placements):
            guard value != .automatic else { return }
            for bar in bars(placements) where scope.backgroundVisibility[bar] == nil { scope.backgroundVisibility[bar] = value }
        case .titleMode(let mode):
            if scope.titleMode == nil { scope.titleMode = mode }
        }
    }
}

internal nonisolated struct ToolbarPreferenceView<Content: View>: View, LayoutView {
    let content: Content
    let preference: ToolbarPreference
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let scope = engine.toolbarScope { preference.apply(to: scope) }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

extension View {
    public nonisolated func toolbar<Content>(@ToolbarContentBuilder content: () -> Content) -> some View where Content : ToolbarContent {
        NavigationToolbarView(content: self, toolbar: content())
    }

    public nonisolated func toolbar<Content>(@ViewBuilder content: () -> Content) -> some View where Content : View {
        NavigationToolbarView(content: self, toolbar: ToolbarViewsContent(content: content()))
    }

    public nonisolated func toolbar(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {
        ToolbarPreferenceView(content: self, preference: .visibility(visibility, bars))
    }

    public nonisolated func toolbarBackground<S>(_ style: S, for bars: ToolbarPlacement...) -> some View where S : ShapeStyle {
        ToolbarPreferenceView(content: self, preference: .backgroundStyle(style, bars))
    }

    public nonisolated func toolbarBackground(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {
        ToolbarPreferenceView(content: self, preference: .backgroundVisibility(visibility, bars))
    }

    public nonisolated func navigationBarTitleDisplayMode(_ displayMode: NavigationBarItem.TitleDisplayMode) -> some View {
        ToolbarPreferenceView(content: self, preference: .titleMode(displayMode))
    }
}
