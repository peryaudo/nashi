// SPDX-License-Identifier: Apache-2.0

// TabView and its tabs: docs/spec/SwiftUI/TabView.md.

// The tabs are read and laid out in TabViewLayout.swift, and the bar is drawn in TabBar.swift.

internal import NashiRuntime

// A result-builder property needs a return of its own type beside its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

private nonisolated func badgeText(_ count: Int) -> Text? {
    count == 0 ? nil : Text(verbatim: count.formatted())
}

public nonisolated struct TabView<SelectionValue, Content> where SelectionValue : Hashable, Content : View {
    internal let selection: Binding<SelectionValue>?
    internal let content: Content
}

extension TabView: View {
    public typealias Body = Never
}

public extension TabView {
    nonisolated init(@ViewBuilder content: () -> Content) where SelectionValue == Int {
        selection = nil
        self.content = content()
    }
    nonisolated init<C>(@TabContentBuilder<Never> content: () -> C) where SelectionValue == Never, Content == TabContentBuilder<Never>.Content<C>, C : TabContent {
        selection = nil
        self.content = TabContentBuilder<Never>.Content(tabs: content())
    }
    nonisolated init(selection: Binding<SelectionValue>?, @ViewBuilder content: () -> Content) {
        self.selection = selection
        self.content = content()
    }
    nonisolated init<C>(selection: Binding<SelectionValue>, @TabContentBuilder<SelectionValue> content: () -> C) where Content == TabContentBuilder<SelectionValue>.Content<C>, C : TabContent {
        self.selection = selection
        self.content = TabContentBuilder<SelectionValue>.Content(tabs: content())
    }
}

@MainActor @preconcurrency public protocol TabContent<TabValue> {
    associatedtype TabValue : Hashable where Self.TabValue == Self.Body.TabValue
    associatedtype Body : TabContent
    @TabContentBuilder<Self.TabValue> @MainActor @preconcurrency var body: Self.Body { get }
}

public extension TabContent {
    nonisolated func badge(_ count: Int) -> some TabContent<TabValue> { BadgedTabContent(base: self, badge: badgeText(count)) }
    nonisolated func badge(_ label: Text?) -> some TabContent<TabValue> { BadgedTabContent(base: self, badge: label) }
    nonisolated func badge(_ key: LocalizedStringKey) -> some TabContent<TabValue> { BadgedTabContent(base: self, badge: Text(key)) }
    @_disfavoredOverload nonisolated func badge<S>(_ label: S) -> some TabContent<TabValue> where S : StringProtocol { BadgedTabContent(base: self, badge: Text(label)) }
}

// The parts of a builder's block.
internal nonisolated struct TabContentBlock<TabValue: Hashable> {
    let parts: [any TabContent]
}

extension TabContentBlock: TabContent, TabEntrySource {
    var body: TabContentBlock<TabValue> { return nashiUnimplemented("TabContent.body", returning: Self.self) }
    @MainActor var tabEntries: [TabEntry] { parts.flatMap { entries(of: $0) } }
}

internal nonisolated struct BadgedTabContent<Base: TabContent> {
    let base: Base
    let badge: Text?
}

extension BadgedTabContent: TabContent, TabEntrySource {
    typealias TabValue = Base.TabValue
    var body: BadgedTabContent<Base> { return nashiUnimplemented("TabContent.body", returning: Self.self) }
    @MainActor var tabEntries: [TabEntry] {
        entries(of: base).map {
            var entry = $0
            entry.badge = badge
            return entry
        }
    }
}

@resultBuilder public struct TabContentBuilder<TabValue> where TabValue : Hashable {
    public nonisolated struct Content<C> where C : TabContent {
        internal let tabs: C
    }

    public static func buildExpression(_ content: some TabContent<TabValue>) -> some TabContent<TabValue> { content }
    public static func buildBlock(_ content: some TabContent<TabValue>) -> some TabContent<TabValue> { content }
    public static func buildBlock<C0, C1>(_ c0: C0, _ c1: C1) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C0.TabValue == C1.TabValue { TabContentBlock<TabValue>(parts: [c0, c1]) }
    public static func buildBlock<C0, C1, C2>(_ c0: C0, _ c1: C1, _ c2: C2) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2]) }
    public static func buildBlock<C0, C1, C2, C3>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3]) }
    public static func buildBlock<C0, C1, C2, C3, C4>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3, c4]) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3, c4, c5]) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3, c4, c5, c6]) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C7 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3, c4, c5, c6, c7]) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C7 : TabContent, C8 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue, C7.TabValue == C8.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3, c4, c5, c6, c7, c8]) }
    public static func buildBlock<C0, C1, C2, C3, C4, C5, C6, C7, C8, C9>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> some TabContent<TabValue> where TabValue == C0.TabValue, C0 : TabContent, C1 : TabContent, C2 : TabContent, C3 : TabContent, C4 : TabContent, C5 : TabContent, C6 : TabContent, C7 : TabContent, C8 : TabContent, C9 : TabContent, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue, C7.TabValue == C8.TabValue, C8.TabValue == C9.TabValue { TabContentBlock<TabValue>(parts: [c0, c1, c2, c3, c4, c5, c6, c7, c8, c9]) }
}

extension TabContentBuilder.Content: View {
    public typealias Body = Never
}

public struct Tab<Value, Content, Label> {
    internal let value: Value?
    internal let content: Content
    internal let label: Label
}

extension Tab: TabContent where Value : Hashable, Content : View, Label : View {
    public typealias TabValue = Value
    public var body: Tab<Value, Content, Label> { return nashiUnimplemented("Tab.body", returning: Self.self) }
}

extension Tab: TabEntrySource where Value : Hashable, Content : View, Label : View {
    @MainActor internal var tabEntries: [TabEntry] {
        var entry = TabEntry(tag: value.map { $0 as Any }, identity: value.map { AnyHashable($0) }, content: content)
        if let title = label as? DefaultTabLabel {
            entry.title = title.title
            entry.image = title.image
        } else {
            readTabLabel(label, into: &entry)
        }
        return [entry]
    }
}

public extension Tab where Value : Hashable, Content : View, Label == EmptyView {
    nonisolated init(@ViewBuilder content: () -> Content) {
        self.value = nil
        self.content = content()
        self.label = EmptyView()
    }
    nonisolated init(value: Value, @ViewBuilder content: () -> Content) {
        self.value = .some(value)
        self.content = content()
        self.label = EmptyView()
    }
    nonisolated init<V>(value: V, @ViewBuilder content: () -> Content) where Value == V?, V : Hashable {
        self.value = .some(value)
        self.content = content()
        self.label = EmptyView()
    }
}

public extension Tab where Value : Hashable, Content : View, Label : View {
    nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.value = nil
        self.content = content()
        self.label = label()
    }
    nonisolated init(value: Value, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.value = .some(value)
        self.content = content()
        self.label = label()
    }
    nonisolated init<V>(value: V, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) where Value == V?, V : Hashable {
        self.value = .some(value)
        self.content = content()
        self.label = label()
    }
}

public extension Tab where Value : Hashable, Content : View, Label == DefaultTabLabel {
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) {
        self.value = nil
        self.content = content()
        self.label = DefaultTabLabel(title: Text(titleKey), image: .symbol(systemImage))
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.value = nil
        self.content = content()
        self.label = DefaultTabLabel(title: Text(title), image: .symbol(systemImage))
    }
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, value: Value, @ViewBuilder content: () -> Content) {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(titleKey), image: .symbol(systemImage))
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, systemImage: String, value: Value, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(title), image: .symbol(systemImage))
    }
    nonisolated init<T>(_ titleKey: LocalizedStringKey, systemImage: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, T : Hashable {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(titleKey), image: .symbol(systemImage))
    }
    @_disfavoredOverload nonisolated init<S, T>(_ title: S, systemImage: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, S : StringProtocol, T : Hashable {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(title), image: .symbol(systemImage))
    }
    nonisolated init(_ titleKey: LocalizedStringKey, image: String, @ViewBuilder content: () -> Content) {
        self.value = nil
        self.content = content()
        self.label = DefaultTabLabel(title: Text(titleKey), image: .named(image))
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, image: String, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.value = nil
        self.content = content()
        self.label = DefaultTabLabel(title: Text(title), image: .named(image))
    }
    nonisolated init(_ titleKey: LocalizedStringKey, image: String, value: Value, @ViewBuilder content: () -> Content) {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(titleKey), image: .named(image))
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, image: String, value: Value, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(title), image: .named(image))
    }
    nonisolated init<T>(_ titleKey: LocalizedStringKey, image: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, T : Hashable {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(titleKey), image: .named(image))
    }
    @_disfavoredOverload nonisolated init<S, T>(_ title: S, image: String, value: T, @ViewBuilder content: () -> Content) where Value == T?, S : StringProtocol, T : Hashable {
        self.value = .some(value)
        self.content = content()
        self.label = DefaultTabLabel(title: Text(title), image: .named(image))
    }
}

public nonisolated struct DefaultTabLabel {
    internal let title: Text
    internal let image: TabImage
}

extension DefaultTabLabel: View {
    public typealias Body = Never
}

public extension View {
    nonisolated func tabItem<V>(@ViewBuilder _ label: () -> V) -> some View where V : View { TabItemView(content: self, label: label()) }
    nonisolated func badge(_ count: Int) -> some View { BadgeView(content: self, badge: badgeText(count)) }
    nonisolated func badge(_ label: Text?) -> some View { BadgeView(content: self, badge: label) }
    nonisolated func badge(_ key: LocalizedStringKey?) -> some View { BadgeView(content: self, badge: key.map { Text($0) }) }
    @_disfavoredOverload nonisolated func badge<S>(_ label: S?) -> some View where S : StringProtocol { BadgeView(content: self, badge: label.map { Text($0) }) }
}
