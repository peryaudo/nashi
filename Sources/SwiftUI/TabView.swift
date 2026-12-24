// SPDX-License-Identifier: Apache-2.0

// TabView and its tabs: docs/spec/SwiftUI/TabView.md.

internal import NashiRuntime

// Give an opaque or non-Never declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public nonisolated struct TabView<SelectionValue, Content> where SelectionValue : Hashable, Content : View {}

extension TabView: View {
    public typealias Body = Never
}

public extension TabView {
    nonisolated init(@ViewBuilder content: () -> Content) where SelectionValue == Never { nashiUnimplemented("TabView.init(content:)") }
    nonisolated init<C>(@TabContentBuilder<Never> content: () -> C) where SelectionValue == Never, Content == TabContentBuilder<Never>.Content<C>, C : TabContent { nashiUnimplemented("TabView.init(content:)") }
    nonisolated init(selection: Binding<SelectionValue>?, @ViewBuilder content: () -> Content) { nashiUnimplemented("TabView.init(selection:content:)") }
    nonisolated init<C>(selection: Binding<SelectionValue>, @TabContentBuilder<SelectionValue> content: () -> C) where Content == TabContentBuilder<SelectionValue>.Content<C>, C : TabContent { nashiUnimplemented("TabView.init(selection:content:)") }
}

@MainActor @preconcurrency public protocol TabContent<TabValue> {
    associatedtype TabValue : Hashable where Self.TabValue == Self.Body.TabValue
    associatedtype Body : TabContent
    @TabContentBuilder<Self.TabValue> @MainActor @preconcurrency var body: Self.Body { get }
}

public extension TabContent {
    nonisolated func badge(_ count: Int) -> some TabContent<TabValue> { nashiUnimplemented("TabContent.badge(_:)", returning: Self.self) }
    nonisolated func badge(_ label: Text?) -> some TabContent<TabValue> { nashiUnimplemented("TabContent.badge(_:)", returning: Self.self) }
    nonisolated func badge(_ key: LocalizedStringKey) -> some TabContent<TabValue> { nashiUnimplemented("TabContent.badge(_:)", returning: Self.self) }
    @_disfavoredOverload nonisolated func badge<S>(_ label: S) -> some TabContent<TabValue> where S : StringProtocol { nashiUnimplemented("TabContent.badge(_:)", returning: Self.self) }
}

// The result type of the builder's trapping declarations.
internal nonisolated struct TabContentPlaceholder<TabValue: Hashable> {}

extension TabContentPlaceholder: TabContent {
    var body: TabContentPlaceholder<TabValue> { return nashiUnimplemented("TabContent.body", returning: Self.self) }
}

@resultBuilder public struct TabContentBuilder<TabValue> where TabValue : Hashable {
    public nonisolated struct Content<C> where C : TabContent {}

    public static func buildExpression(_ content: some TabContent<TabValue>) -> some TabContent<TabValue> { nashiUnimplemented("TabContentBuilder.buildExpression(_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock(_ content: some TabContent<TabValue>) -> some TabContent<TabValue> { nashiUnimplemented("TabContentBuilder.buildBlock(_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1>(_ c0: C0, _ c1: C1) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C0.TabValue == C1.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2>(_ c0: C0, _ c1: C1, _ c2: C2) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3, C4>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C7 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C7 : TabContent, C8 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue, C7.TabValue == C8.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:_:_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8, C9>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C7 : TabContent, C8 : TabContent, C9 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue, C7.TabValue == C8.TabValue, C8.TabValue == C9.TabValue { nashiUnimplemented("TabContentBuilder.buildBlock(_:_:_:_:_:_:_:_:_:_:)", returning: TabContentPlaceholder<TabValue>.self) }
}

extension TabContentBuilder.Content: View {
    public typealias Body = Never
}

public struct Tab<Value, Content, Label> {}

extension Tab: TabContent where Value : Hashable, Content : View, Label : View {
    public typealias TabValue = Value
    public var body: Tab<Value, Content, Label> { return nashiUnimplemented("Tab.body", returning: Self.self) }
}

public extension Tab where Value : Hashable, Content : View, Label == EmptyView {
    nonisolated init(@ViewBuilder content: () -> Content) { nashiUnimplemented("Tab.init(content:)") }
    nonisolated init(value: Value, @ViewBuilder content: () -> Content) { nashiUnimplemented("Tab.init(value:content:)") }
    nonisolated init<V>(value: V, @ViewBuilder content: () -> Content) where Value == V?, V : Hashable { nashiUnimplemented("Tab.init(value:content:)") }
}

public extension Tab where Value : Hashable, Content : View, Label : View {
    nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) { nashiUnimplemented("Tab.init(content:label:)") }
    nonisolated init(value: Value, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) { nashiUnimplemented("Tab.init(value:content:label:)") }
    nonisolated init<V>(value: V, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) where Value == V?, V : Hashable { nashiUnimplemented("Tab.init(value:content:label:)") }
}

public extension Tab where Value : Hashable, Content : View, Label == DefaultTabLabel {
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) { nashiUnimplemented("Tab.init(_:systemImage:content:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) where S : StringProtocol { nashiUnimplemented("Tab.init(_:systemImage:content:)") }
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, value: Value, @ViewBuilder content: () -> Content) { nashiUnimplemented("Tab.init(_:systemImage:value:content:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, systemImage: String, value: Value, @ViewBuilder content: () -> Content) where S : StringProtocol { nashiUnimplemented("Tab.init(_:systemImage:value:content:)") }
    nonisolated init<T>(_ titleKey: LocalizedStringKey, systemImage: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, T : Hashable { nashiUnimplemented("Tab.init(_:systemImage:value:content:)") }
    @_disfavoredOverload nonisolated init<S, T>(_ title: S, systemImage: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, S : StringProtocol, T : Hashable { nashiUnimplemented("Tab.init(_:systemImage:value:content:)") }
    nonisolated init(_ titleKey: LocalizedStringKey, image: String, @ViewBuilder content: () -> Content) { nashiUnimplemented("Tab.init(_:image:content:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, image: String, @ViewBuilder content: () -> Content) where S : StringProtocol { nashiUnimplemented("Tab.init(_:image:content:)") }
    nonisolated init(_ titleKey: LocalizedStringKey, image: String, value: Value, @ViewBuilder content: () -> Content) { nashiUnimplemented("Tab.init(_:image:value:content:)") }
    @_disfavoredOverload nonisolated init<S>(_ title: S, image: String, value: Value, @ViewBuilder content: () -> Content) where S : StringProtocol { nashiUnimplemented("Tab.init(_:image:value:content:)") }
    nonisolated init<T>(_ titleKey: LocalizedStringKey, image: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, T : Hashable { nashiUnimplemented("Tab.init(_:image:value:content:)") }
    @_disfavoredOverload nonisolated init<S, T>(_ title: S, image: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, S : StringProtocol, T : Hashable { nashiUnimplemented("Tab.init(_:image:value:content:)") }
}

public nonisolated struct DefaultTabLabel {}

extension DefaultTabLabel: View {
    public typealias Body = Never
}

public extension View {
    nonisolated func tabItem<V>(@ViewBuilder _ label: () -> V) -> some View where V : View { nashiUnimplemented("View.tabItem(_:)") }
    nonisolated func badge(_ count: Int) -> some View { nashiUnimplemented("View.badge(_:)") }
    nonisolated func badge(_ label: Text?) -> some View { nashiUnimplemented("View.badge(_:)") }
    nonisolated func badge(_ key: LocalizedStringKey?) -> some View { nashiUnimplemented("View.badge(_:)") }
    @_disfavoredOverload nonisolated func badge<S>(_ label: S?) -> some View where S : StringProtocol { nashiUnimplemented("View.badge(_:)") }
}
