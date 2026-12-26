// SPDX-License-Identifier: Apache-2.0

// Form, LabeledContent, titled toggles and ContentUnavailableView: docs/spec/SwiftUI/FormParts.md.

import Foundation
import UIKit
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

// MARK: - Form

public nonisolated struct Form<Content>: View where Content : View {
    internal let content: Content
    public nonisolated init(@ViewBuilder content: () -> Content) { self.content = content() }
    // A form is laid out as a list with no style of its own (memo, D2 and U1).
    public var body: some View { ListLayoutView(content: content, isForm: true) }
}

/// Set for the rows of a form, where a control is not sized as in a list's row.
internal enum FormRowKey: EnvironmentKey {
    static let defaultValue = false
}

// MARK: - LabeledContent

public nonisolated struct LabeledContent<Label, Content> {
    internal let label: Label
    internal let content: Content
}

extension LabeledContent: View where Label : View, Content : View {
    public var body: some View { return nashiUnimplemented("LabeledContent.body", returning: EmptyView.self) }
}

extension LabeledContent where Label : View, Content : View {
    public nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        (self.content, self.label) = (content(), label())
    }
}

extension LabeledContent where Label == Text, Content : View {
    public nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { Text(titleKey) })
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.init(content: content, label: { Text(title) })
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { Text(resource: titleResource) })
    }
}

extension LabeledContent where Label == Text, Content == Text {
    public nonisolated init<S>(_ titleKey: LocalizedStringKey, value: S) where S : StringProtocol {
        self.init(titleKey, content: { Text(value) })
    }
    @_disfavoredOverload public nonisolated init<S1, S2>(_ title: S1, value: S2) where S1 : StringProtocol, S2 : StringProtocol {
        self.init(title, content: { Text(value) })
    }
    @_disfavoredOverload public nonisolated init<S>(_ titleResource: LocalizedStringResource, value: S) where S : StringProtocol {
        self.init(titleResource, content: { Text(value) })
    }
    public nonisolated init<F>(_ titleKey: LocalizedStringKey, value: F.FormatInput, format: F)
    where F : FormatStyle, F.FormatInput : Equatable, F.FormatOutput == String {
        self.init(titleKey, content: { Text(format.format(value)) })
    }
    @_disfavoredOverload public nonisolated init<S, F>(_ title: S, value: F.FormatInput, format: F)
    where S : StringProtocol, F : FormatStyle, F.FormatInput : Equatable, F.FormatOutput == String {
        self.init(title, content: { Text(format.format(value)) })
    }
    @_disfavoredOverload public nonisolated init<F>(_ titleResource: LocalizedStringResource, value: F.FormatInput, format: F)
    where F : FormatStyle, F.FormatInput : Equatable, F.FormatOutput == String {
        self.init(titleResource, content: { Text(format.format(value)) })
    }
}

/// Set for the label of a labeled content, where a list's label hangs its icon in the leading column.
private enum LabeledContentLabelKey: EnvironmentKey {
    static let defaultValue = false
}

/// The list's labels tell the labeled content around them that their icon needs the column.
@MainActor private enum HangingIcon {
    static var column = false
}

@MainActor private protocol TitleAndSubtitle: ContainerView {}
extension TupleView: TitleAndSubtitle {}

/// The views of a label builder. In a list's row, two or more are a title over subtitles (memo,
/// D6, D11 and U12). Elsewhere they stack as views do; a labeled content still gives the later
/// ones the secondary color (public probe `labeled_outside_title_and_subtitle`).
@MainActor internal func titledLabel<V: View>(_ label: V, engine: ViewEngine, node: ViewNode, environment: EnvironmentValues,
                                              revision: Int, secondaryOutsideList: Bool = false) -> ViewLayout {
    let inRow = engine.isBuildingList && !environment[ListHeaderKey.self]
    guard let tuple = label as? any TitleAndSubtitle, inRow || secondaryOutsideList else {
        let built = engine.build(label, node: node, environment: environment, revision: revision)
        guard let members = built.members else { return built }
        return stackLayout(members, axis: false, spacing: nil, alignment: .leading, environment: environment)
    }
    var subtitle = environment
    if inRow {
        subtitle.font = .subheadline
        subtitle.foregroundPaint = .faded(environment.foregroundPaint ?? .color(Color(UIColor.label)), level: 1)
    } else {
        subtitle.foregroundPaint = ForegroundPaint.level(1).over(environment.foregroundPaint)
    }
    let parts = tuple.children().enumerated().map { index, child in
        engine.build(child.view, node: node.child(index), environment: index == 0 ? environment : subtitle,
                     revision: revision)
    }
    // A row puts 4 points between a title and its subtitle.
    return stackLayout(parts, axis: false, spacing: inRow ? 4 : nil, alignment: .leading, environment: environment)
}

extension LabeledContent: LayoutView where Label : View, Content : View {
    /// The label leading and the value trailing, 8 points or more apart, centered on each other. In
    /// a list's row where the two do not fit on a line, the value stands 4 points under the label
    /// (public probe `labeled_long_value_alignment`).
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let inRow = engine.isBuildingList && !environment[ListHeaderKey.self]
        var labelEnvironment = environment
        labelEnvironment[LabeledContentLabelKey.self] = true
        let outer = HangingIcon.column
        HangingIcon.column = false
        let title = titledLabel(self.label, engine: engine, node: node.child(0), environment: labelEnvironment,
                                revision: revision, secondaryOutsideList: true)
        let column: CGFloat = HangingIcon.column ? 40 : 0
        HangingIcon.column = outer
        var valueEnvironment = environment
        valueEnvironment.foregroundPaint = ForegroundPaint.level(1).over(environment.foregroundPaint)
        var value = engine.build(content, node: node.child(1), environment: valueEnvironment, revision: revision)
        // Several views stack in a row and stand side by side elsewhere (public probe `labeled_content_two_views`).
        if let members = value.members {
            value = stackLayout(members, axis: !inRow, spacing: nil, alignment: inRow ? .leading : .center,
                                environment: valueEnvironment)
        }
        let gap: CGFloat = 8
        @MainActor func unbounded(_ width: CGFloat) -> Bool { width.isNaN || width == .greatestFiniteMagnitude }
        @MainActor func sizes(_ offer: CGSize) -> (title: CGSize, value: CGSize, stacked: Bool) {
            func measure(_ layout: ViewLayout, _ width: CGFloat) -> CGSize {
                layout.size(CGSize(width: width, height: offer.height))
            }
            guard offer.width.isFinite && !unbounded(offer.width) else { return (measure(title, offer.width), measure(value, offer.width), false) }
            let available = max(0, offer.width - column)
            if inRow {
                func ideal(_ layout: ViewLayout) -> CGFloat { layout.size(CGSize(width: CGFloat.nan, height: .nan)).width }
                if ideal(title) + gap + ideal(value) > available {
                    return (measure(title, available), measure(value, available), true)
                }
            }
            let width = max(0, available - gap)
            // The less flexible of the two is offered half; the other takes what it leaves.
            func flexibility(_ layout: ViewLayout) -> CGFloat {
                measure(layout, .infinity).width - measure(layout, 0).width
            }
            if flexibility(title) <= flexibility(value) {
                let first = measure(title, width / 2)
                return (first, measure(value, max(0, width - first.width)), false)
            }
            let first = measure(value, width / 2)
            return (measure(title, max(0, width - first.width)), first, false)
        }
        let below: CGFloat = 4
        return ViewLayout(count: 1, sizing: { offer in
            let parts = sizes(offer)
            if parts.stacked {
                return CGSize(width: column + max(parts.title.width, parts.value.width),
                              height: parts.title.height + below + parts.value.height)
            }
            let natural = column + parts.title.width + gap + parts.value.width
            let width = unbounded(offer.width) ? natural : max(natural, offer.width)
            return CGSize(width: width, height: max(parts.title.height, parts.value.height))
        }, draw: { rect, proposal in
            // A stacked pair is narrower than its offer, so it is measured by the offer again.
            let parts = sizes(CGSize(width: max(rect.width, proposal.width), height: rect.height))
            let rtl = environment.layoutDirection == .rightToLeft
            func place(_ size: CGSize, leading: CGFloat, y: CGFloat) -> CGRect {
                CGRect(x: rtl ? rect.maxX - leading - size.width : rect.minX + leading, y: y,
                       width: size.width, height: size.height)
            }
            let titleY = parts.stacked ? rect.minY : rect.midY - parts.title.height / 2
            let valueY = parts.stacked ? rect.minY + parts.title.height + below : rect.midY - parts.value.height / 2
            var preferences = title.render(in: place(parts.title, leading: column, y: titleY))
            let valueLeading = parts.stacked ? column : rect.width - parts.value.width
            merge(&preferences, value.render(in: place(parts.value, leading: valueLeading, y: valueY)))
            return preferences
        })
    }
}

extension Label {
    /// In a list, the label of a labeled content is as large as its title, and its icon hangs
    /// in the column before it (public probe `labeled_symbol_label_in_form`).
    @MainActor func hangingIconLayout(icon: ViewLayout, title: ViewLayout,
                                      environment: EnvironmentValues) -> ViewLayout? {
        guard environment[LabeledContentLabelKey.self] else { return nil }
        HangingIcon.column = true
        let rtl = environment.layoutDirection == .rightToLeft
        var layout = ViewLayout(count: 1, sizing: { title.size($0) }, textSpacing: title.textSpacing,
                                draw: { rect, proposal in
            let size = icon.size(CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude))
            let titleAscent = title.baselines?(rect.size)?.first ?? rect.height
            let top = titleAscent - (icon.baselines?(size)?.first ?? size.height)
            let lead = 40 - (28 - size.width) / 2
            var preferences = icon.render(in: CGRect(x: rtl ? rect.maxX + lead - size.width : rect.minX - lead,
                                                     y: rect.minY + top, width: size.width, height: size.height))
            merge(&preferences, title.render(in: rect, proposal: proposal))
            return preferences
        })
        layout.baselines = title.baselines
        return layout
    }
}

// MARK: - Toggle with a title

extension Toggle where Label == Text {
    public nonisolated init(_ titleKey: LocalizedStringKey, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, isOn: Binding<Bool>) where S : StringProtocol {
        self.init(isOn: isOn) { Text(title) }
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { Text(resource: titleResource) }
    }
}

extension Toggle where Label == SwiftUI.Label<Text, Image> {
    public nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { SwiftUI.Label(titleKey, systemImage: systemImage) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, systemImage: String, isOn: Binding<Bool>) where S : StringProtocol {
        self.init(isOn: isOn) { SwiftUI.Label(title, systemImage: systemImage) }
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { SwiftUI.Label(titleResource, systemImage: systemImage) }
    }
}

/// In a list's row a toggle is as high as its label, and the switch overhangs it (public probes
/// `toggle_titled_form_row`, `toggle_title_and_subtitle`); elsewhere the switch sets the least height.
@MainActor internal func minimumToggleHeight(engine: ViewEngine, environment: EnvironmentValues) -> CGFloat {
    engine.isBuildingList && !environment[ListHeaderKey.self] ? 0 : 28
}

// MARK: - A list's scroll view

extension ListEditingScrollContainer {
    /// A list bounces vertically even when its rows fit (public probe `form_short_content_scrolling`).
    static func forList() -> ListEditingScrollContainer {
        let scroll = ListEditingScrollContainer(frame: .zero)
        scroll.alwaysBounceVertical = true
        return scroll
    }
}

extension ListScrollContainer {
    /// A list's scroll view scrolls (public probe `form_short_content_scrolling`); turning that off is not built.
    var listScrollsEnabled: Bool { true }
    func setListScrollsEnabled(_ enabled: Bool) {
        if !enabled { nashiUnimplemented("UIScrollView.isScrollEnabled") }
    }
}

// MARK: - ContentUnavailableView

public nonisolated struct ContentUnavailableView<Label, Description, Actions>: View
where Label : View, Description : View, Actions : View {
    internal let label: Label
    internal let descriptionView: Description
    internal let actions: Actions
    public nonisolated init(@ViewBuilder label: () -> Label,
                            @ViewBuilder description: () -> Description = { EmptyView() },
                            @ViewBuilder actions: () -> Actions = { EmptyView() }) {
        (self.label, self.descriptionView, self.actions) = (label(), description(), actions())
    }
    public var body: some View { return nashiUnimplemented("ContentUnavailableView.body", returning: EmptyView.self) }
}

/// Set for the label of an unavailable content, whose `Label` stands its icon over its title.
private enum UnavailableLabelKey: EnvironmentKey {
    static let defaultValue = false
}

extension ContentUnavailableView: LayoutView {
    /// The parts in a column centered in the offer: the label, 3 points, the description and
    /// 20 points where there is one, and the actions 15 points apart. The margins are 32 points
    /// at the sides and 16 above and below (public probes `unavailable_custom_slot_frames`,
    /// `unavailable_omitted_slot_placement`).
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var common = environment
        common.multilineTextAlignment = .center
        let secondary = ForegroundPaint.color(Color(UIColor.secondaryLabel))
        var labelEnvironment = common
        labelEnvironment.font = .title2
        labelEnvironment[UnavailableLabelKey.self] = true
        var descriptionEnvironment = common
        descriptionEnvironment.font = .subheadline
        descriptionEnvironment.foregroundPaint = environment.foregroundPaint ?? secondary
        var actionEnvironment = common
        actionEnvironment.font = .subheadline
        @MainActor func column(_ layout: ViewLayout, spacing: CGFloat?, _ environment: EnvironmentValues) -> ViewLayout {
            guard let members = layout.members, !members.isEmpty else { return layout }
            return stackLayout(members, axis: false, spacing: spacing, alignment: .center, environment: environment)
        }
        let title = column(engine.build(label, node: node.child(0), environment: labelEnvironment, revision: revision),
                           spacing: nil, labelEnvironment)
        let detail = column(engine.build(descriptionView, node: node.child(1), environment: descriptionEnvironment,
                                         revision: revision), spacing: nil, descriptionEnvironment)
        let buttons = column(engine.build(actions, node: node.child(2), environment: actionEnvironment,
                                          revision: revision), spacing: 15, actionEnvironment)
        let side: CGFloat = 32, edge: CGFloat = 16
        @MainActor func unbounded(_ value: CGFloat) -> Bool { value.isNaN || value == .greatestFiniteMagnitude }
        @MainActor func parts(_ offer: CGSize) -> (frames: [(ViewLayout, CGSize, CGFloat)], size: CGSize) {
            let width = unbounded(offer.width) ? offer.width : max(0, offer.width - 2 * side)
            let proposal = CGSize(width: width, height: .nan)
            var frames: [(ViewLayout, CGSize, CGFloat)] = []
            var y: CGFloat = 0
            let first = title.size(proposal)
            frames.append((title, first, y))
            y += first.height + 3
            if detail.count > 0 {
                let size = detail.size(proposal)
                frames.append((detail, size, y))
                y += size.height + 20
            }
            if buttons.count > 0 {
                let size = buttons.size(proposal)
                frames.append((buttons, size, y))
                y += size.height
            }
            return (frames, CGSize(width: frames.map(\.1.width).max() ?? 0, height: y))
        }
        return ViewLayout(count: 1, sizing: { offer in
            let size = parts(offer).size
            return CGSize(width: unbounded(offer.width) ? size.width + 2 * side : max(offer.width, size.width),
                          height: unbounded(offer.height) ? size.height + 2 * edge : max(offer.height, size.height))
        }, draw: { rect, _ in
            let content = parts(rect.size)
            let top = rect.midY - content.size.height / 2
            var preferences: Preferences = [:]
            for (layout, size, y) in content.frames {
                merge(&preferences, layout.render(in: CGRect(x: rect.midX - size.width / 2, y: top + y,
                                                             width: size.width, height: size.height)))
            }
            return preferences
        })
    }
}

extension Label {
    /// The icon, a symbol at 48 points in the secondary color, 15 points over the title (public probes
    /// `unavailable_label_parts_frames`, `unavailable_symbol_title_parts`).
    @MainActor func unavailableLayout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues,
                                      revision: Int) -> ViewLayout? {
        guard environment[UnavailableLabelKey.self] else { return nil }
        var titleEnvironment = environment
        titleEnvironment[UnavailableLabelKey.self] = false
        // A label's title is bold; a text given as the label is not.
        titleEnvironment.font = .title2.bold()
        var iconEnvironment = titleEnvironment
        iconEnvironment.font = .system(size: 48)
        iconEnvironment.foregroundPaint = .color(Color(UIColor.secondaryLabel))
        let icon = engine.build(self.icon, node: node.child(0), environment: iconEnvironment, revision: revision)
        let title = engine.build(self.title, node: node.child(1), environment: titleEnvironment, revision: revision)
        let gap: CGFloat = 15
        @MainActor func sizes(_ offer: CGSize) -> (icon: CGSize, title: CGSize) {
            (icon.size(CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude)),
             title.size(offer))
        }
        return ViewLayout(count: 1, sizing: { offer in
            let parts = sizes(offer)
            return CGSize(width: max(parts.icon.width, parts.title.width), height: parts.icon.height + gap + parts.title.height)
        }, draw: { rect, _ in
            let parts = sizes(rect.size)
            var preferences = icon.render(in: CGRect(x: rect.midX - parts.icon.width / 2, y: rect.minY,
                                                     width: parts.icon.width, height: parts.icon.height))
            merge(&preferences, title.render(in: CGRect(x: rect.midX - parts.title.width / 2,
                                                        y: rect.minY + parts.icon.height + gap,
                                                        width: parts.title.width, height: parts.title.height)))
            return preferences
        })
    }
}

extension ContentUnavailableView where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
    private nonisolated init(title: Text, icon: Image, description: Text?) {
        self.init(label: { SwiftUI.Label(title: title, icon: icon) }, description: { description })
    }
    public nonisolated init(_ title: LocalizedStringKey, systemImage name: String, description: Text? = nil) {
        self.init(title: Text(title), icon: Image(systemName: name), description: description)
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, systemImage name: String, description: Text? = nil) where S : StringProtocol {
        self.init(title: Text(title), icon: Image(systemName: name), description: description)
    }
    @_disfavoredOverload public nonisolated init(_ title: LocalizedStringResource, systemImage name: String, description: Text? = nil) {
        self.init(title: Text(resource: title), icon: Image(systemName: name), description: description)
    }
    public nonisolated init(_ title: LocalizedStringKey, image name: String, description: Text? = nil) {
        self.init(title: Text(title), icon: Image(name), description: description)
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, image name: String, description: Text? = nil) where S : StringProtocol {
        self.init(title: Text(title), icon: Image(name), description: description)
    }
    @_disfavoredOverload public nonisolated init(_ title: LocalizedStringResource, image name: String, description: Text? = nil) {
        self.init(title: Text(resource: title), icon: Image(name), description: description)
    }
}

extension ContentUnavailableView where Label == SearchUnavailableContent.Label,
                                       Description == SearchUnavailableContent.Description,
                                       Actions == SearchUnavailableContent.Actions {
    public static var search: ContentUnavailableView<SearchUnavailableContent.Label, SearchUnavailableContent.Description, SearchUnavailableContent.Actions> {
        ContentUnavailableView(label: { SearchUnavailableContent.Label(text: nil) },
                               description: { SearchUnavailableContent.Description() },
                               actions: { SearchUnavailableContent.Actions() })
    }
    public static func search(text: String) -> ContentUnavailableView<Label, Description, Actions> {
        ContentUnavailableView(label: { SearchUnavailableContent.Label(text: text) },
                               description: { SearchUnavailableContent.Description() },
                               actions: { SearchUnavailableContent.Actions() })
    }
}

public struct SearchUnavailableContent {
    public nonisolated struct Label: View {
        /// The query; nil takes that of the searchable hierarchy around the view.
        internal let text: String?
        fileprivate nonisolated init(text: String?) { self.text = text }
        @MainActor public var body: some View { SearchUnavailableTitle(text: text) }
    }
    public nonisolated struct Description: View {
        fileprivate nonisolated init() {}
        public var body: some View { Text(verbatim: "Check the spelling or try a new search.") }
    }
    public nonisolated struct Actions: View {
        fileprivate nonisolated init() {}
        public var body: some View { EmptyView() }
    }
}

/// The wording is the one that equals the recorded ink (public probes `unavailable_search_*`).
@MainActor private struct SearchUnavailableTitle: View {
    let text: String?
    @Environment(\.self) private var environment
    var body: some View {
        let searched = environment[SearchSessionKey.self]?.binding.wrappedValue
        let query = text ?? searched ?? ""
        return SwiftUI.Label(title: Text(verbatim: query.isEmpty ? "No Results" : "No Results for \u{201C}\(query)\u{201D}"),
                             icon: Image(systemName: "magnifyingglass"))
    }
}
