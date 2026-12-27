// SPDX-License-Identifier: Apache-2.0

// Footers, row traits, list styles, content margins and row editing: docs/spec/SwiftUI/ListStyling.md.

import CoreGraphics
import Foundation
import UIKit
internal import NashiRuntime

// MARK: - Deleting and moving

public protocol DynamicViewContent<Data>: View {
    associatedtype Data: Collection
    var data: Data { get }
}

extension ForEach: DynamicViewContent where Content: View {}

extension ModifiedContent: DynamicViewContent where Content: DynamicViewContent, Modifier: ViewModifier {
    public var data: Content.Data { content.data }
}

extension DynamicViewContent {
    public nonisolated func onDelete(perform action: ((IndexSet) -> Void)?) -> some DynamicViewContent {
        var traits = ListRowTraits()
        traits.delete = action
        return ListTraitView(content: self, traits: traits)
    }
    public nonisolated func onMove(perform action: ((IndexSet, Int) -> Void)?) -> some DynamicViewContent {
        var traits = ListRowTraits()
        traits.move = action
        return ListTraitView(content: self, traits: traits)
    }
}

// MARK: - Row traits

/// The inset of each edge: not written, written as the default (`.some(nil)`), or a length.
internal struct ListInsets {
    var top: CGFloat??
    var leading: CGFloat??
    var bottom: CGFloat??
    var trailing: CGFloat??

    init() {}

    init(_ edges: Edge.Set, _ values: EdgeInsets?) {
        if edges.contains(.top) { top = .some(values?.top) }
        if edges.contains(.leading) { leading = .some(values?.leading) }
        if edges.contains(.bottom) { bottom = .some(values?.bottom) }
        if edges.contains(.trailing) { trailing = .some(values?.trailing) }
    }

    mutating func fill(_ outer: ListInsets) {
        top = top ?? outer.top
        leading = leading ?? outer.leading
        bottom = bottom ?? outer.bottom
        trailing = trailing ?? outer.trailing
    }
}

/// A background built with its modifier. A box, since a layout holds the traits of its row.
internal final class ListBackground {
    let layout: ViewLayout
    init(_ layout: ViewLayout) { self.layout = layout }
}

/// What the modifiers around a row say about it. Of two writes the one nearer the row stands.
internal struct ListRowTraits {
    var insets = ListInsets()
    var background: (any View)??
    var backgroundLayout: ListBackground?
    var topSeparator: Visibility?
    var bottomSeparator: Visibility?
    var topTint: Color??
    var bottomTint: Color??
    var delete: ((IndexSet) -> Void)?
    var move: ((IndexSet, Int) -> Void)?
    /// The `ForEach` whose action the row takes, and the row's offset in its data.
    var deleteGroup: ObjectIdentifier?
    var deleteOffset = 0
    var moveGroup: ObjectIdentifier?
    var moveOffset = 0

    mutating func fill(_ outer: ListRowTraits) {
        insets.fill(outer.insets)
        if background == nil { background = outer.background; backgroundLayout = outer.backgroundLayout }
        topSeparator = topSeparator ?? outer.topSeparator
        bottomSeparator = bottomSeparator ?? outer.bottomSeparator
        topTint = topTint ?? outer.topTint
        bottomTint = bottomTint ?? outer.bottomTint
        if delete == nil { delete = outer.delete; deleteGroup = outer.deleteGroup; deleteOffset = outer.deleteOffset }
        if move == nil { move = outer.move; moveGroup = outer.moveGroup; moveOffset = outer.moveOffset }
    }
}

internal nonisolated struct ListTraitView<Content: View>: View, LayoutView, ListSectionView {
    let content: Content
    let traits: ListRowTraits
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var layout = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard engine.isBuildingList else { return layout }
        let backgrounds = node.child(1)
        var offset = 0
        func taken() -> ListRowTraits {
            var result = traits
            result.deleteGroup = ObjectIdentifier(node)
            result.moveGroup = ObjectIdentifier(node)
            result.deleteOffset = offset
            result.moveOffset = offset
            if let view = traits.background ?? nil {
                // The background is no row of the list, whose rows may still be under discovery.
                let prior = (engine.isBuildingList, engine.isDiscoveringListRows)
                (engine.isBuildingList, engine.isDiscoveringListRows) = (false, false)
                result.backgroundLayout = ListBackground(engine.build(view, node: backgrounds.child(offset),
                    environment: environment, revision: revision))
                (engine.isBuildingList, engine.isDiscoveringListRows) = prior
            }
            offset += 1
            return result
        }
        if layout.members == nil && layout.listEntries == nil {
            if layout.count > 0 { layout.listTraits.fill(taken()) }
        } else {
            func applied(_ entry: ListEntry) -> ListEntry {
                switch entry {
                case .row(var row):
                    row.listTraits.fill(taken())
                    return .row(row)
                case .section(let header, let rows):
                    return .section(header: header, rows: rows.map(applied))
                case .footer:
                    return entry
                }
            }
            layout.listEntries = layout.rows.map(applied)
        }
        if traits.delete != nil || traits.move != nil, let data = content as? any DynamicViewContent,
           offset != data.listDataCount {
            nashiUnimplemented("DynamicViewContent.onDelete(perform:) on content without one row for each element")
        }
        return layout
    }
}

extension ViewLayout {
    /// A modifier that makes a new box around a row's view keeps what was written on the row.
    func keepingListTraits(of base: ViewLayout) -> ViewLayout {
        var result = self
        result.listTraits = base.listTraits
        return result
    }
}

extension ListTraitView: DynamicViewContent where Content: DynamicViewContent {
    @MainActor var data: Content.Data { content.data }
}

extension DynamicViewContent {
    @MainActor fileprivate var listDataCount: Int { data.count }
}

private func finite(_ values: [CGFloat?], _ api: String) {
    for case let value? in values where !value.isFinite { nashiUnimplemented("\(api) with a non-finite length") }
}

extension View {
    private nonisolated func listTraits(_ write: (inout ListRowTraits) -> Void) -> ListTraitView<Self> {
        var traits = ListRowTraits()
        write(&traits)
        return ListTraitView(content: self, traits: traits)
    }

    public nonisolated func listRowInsets(_ insets: EdgeInsets?) -> some View {
        finite([insets?.top, insets?.leading, insets?.bottom, insets?.trailing], "View.listRowInsets(_:)")
        return listTraits { $0.insets = ListInsets(.all, insets) }
    }
    public nonisolated func listRowInsets(_ edges: Edge.Set = .all, _ length: CGFloat?) -> some View {
        finite([length], "View.listRowInsets(_:_:)")
        let values = length.map { EdgeInsets(top: $0, leading: $0, bottom: $0, trailing: $0) }
        return listTraits { $0.insets = ListInsets(edges, values) }
    }
    public nonisolated func listRowBackground<V>(_ view: V?) -> some View where V : View {
        listTraits { $0.background = .some(view) }
    }
    public nonisolated func listRowSeparator(_ visibility: Visibility, edges: VerticalEdge.Set = .all) -> some View {
        listTraits {
            if edges.contains(.top) { $0.topSeparator = visibility }
            if edges.contains(.bottom) { $0.bottomSeparator = visibility }
        }
    }
    public nonisolated func listRowSeparatorTint(_ color: Color?, edges: VerticalEdge.Set = .all) -> some View {
        listTraits {
            if edges.contains(.top) { $0.topTint = .some(color) }
            if edges.contains(.bottom) { $0.bottomTint = .some(color) }
        }
    }
}

// MARK: - Section footers

extension Section {
    public init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) where Parent == EmptyView, Content : View, Footer : View {
        self.header = EmptyView(); self.content = content(); self.footer = footer()
    }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Parent, @ViewBuilder footer: () -> Footer) where Parent : View, Content : View, Footer : View {
        self.header = header(); self.content = content(); self.footer = footer()
    }
    public init(header: Parent, footer: Footer, @ViewBuilder content: () -> Content) where Parent : View, Content : View, Footer : View {
        self.header = header; self.content = content(); self.footer = footer
    }
    public init(footer: Footer, @ViewBuilder content: () -> Content) where Parent == EmptyView, Content : View, Footer : View {
        self.header = EmptyView(); self.content = content(); self.footer = footer
    }
}

extension Section where Parent: View, Content: View, Footer: View {
    // The footer is built as the header is; of several views the first stands.
    @MainActor func footerLayout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard let footer else { return ViewLayout() }
        let footerNode = node.child(2)
        var environment = environment
        if engine.isBuildingList || engine.isDiscoveringListRows { environment[ListFooterKey.self] = environment[ListAppearanceKey.self] }
        guard engine.isDiscoveringListRows else {
            return engine.build(footer, node: footerNode, environment: environment, revision: revision)
        }
        let value: any View = (footer as? any ListHeaderTuple)?.firstHeader ?? footer
        if value is EmptyView || (value as? any ContainerView)?.children().isEmpty == true { return ViewLayout() }
        let deferred = ListDeferredRow(node: footerNode) {
            engine.build(value, node: footerNode, environment: environment, revision: revision)
        }
        return ViewLayout(count: 1, rowIdentity: ObjectIdentifier(footerNode), deferredRow: deferred)
    }
}

/// The style of the list around a section's footer, whose text has the header's color and, outside a plain list,
/// the footnote font.
internal enum ListFooterKey: EnvironmentKey {
    static let defaultValue: ListAppearance? = nil
}

// MARK: - Edges

@frozen public enum VerticalEdge: Int8, BitwiseCopyable, Equatable, Hashable, Sendable, CaseIterable, Codable {
    case top, bottom

    @frozen public struct Set: BitwiseCopyable, Equatable, Sendable, OptionSet {
        public typealias RawValue = Int8
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public init(_ e: VerticalEdge) { rawValue = 1 << e.rawValue }
        public static var top: VerticalEdge.Set { VerticalEdge.Set(.top) }
        public static var bottom: VerticalEdge.Set { VerticalEdge.Set(.bottom) }
        public static var all: VerticalEdge.Set { [.top, .bottom] }
    }
}

// MARK: - Scroll background and content margins

public struct ContentMarginPlacement {
    internal enum Kind: Hashable { case automatic, content, indicators }
    internal let kind: Kind
    public static var automatic: ContentMarginPlacement { ContentMarginPlacement(kind: .automatic) }
    public static var scrollContent: ContentMarginPlacement { ContentMarginPlacement(kind: .content) }
    public static var scrollIndicators: ContentMarginPlacement { ContentMarginPlacement(kind: .indicators) }
}

internal struct ContentMarginValues {
    var top: CGFloat?
    var leading: CGFloat?
    var bottom: CGFloat?
    var trailing: CGFloat?
}

internal enum ContentMarginsKey: EnvironmentKey {
    static let defaultValue: [ContentMarginPlacement.Kind: ContentMarginValues] = [:]
}

internal enum ScrollContentBackgroundKey: EnvironmentKey {
    static let defaultValue = Visibility.automatic
}

extension EnvironmentValues {
    internal var listContentMargins: [ContentMarginPlacement.Kind: ContentMarginValues] {
        get { self[ContentMarginsKey.self] }
        set { self[ContentMarginsKey.self] = newValue }
    }
    internal var scrollContentBackgroundVisibility: Visibility {
        get { self[ScrollContentBackgroundKey.self] }
        set { self[ScrollContentBackgroundKey.self] = newValue }
    }
}

extension View {
    public nonisolated func scrollContentBackground(_ visibility: Visibility) -> some View {
        environment(\.scrollContentBackgroundVisibility, visibility)
    }

    private nonisolated func margins(_ edges: Edge.Set, _ values: EdgeInsets?, _ placement: ContentMarginPlacement) -> some View {
        finite([values?.top, values?.leading, values?.bottom, values?.trailing], "View.contentMargins(_:_:for:)")
        return transformEnvironment(\.listContentMargins) { margins in
            var written = margins[placement.kind] ?? ContentMarginValues()
            if edges.contains(.top) { written.top = values?.top }
            if edges.contains(.leading) { written.leading = values?.leading }
            if edges.contains(.bottom) { written.bottom = values?.bottom }
            if edges.contains(.trailing) { written.trailing = values?.trailing }
            margins[placement.kind] = written
        }
    }

    public nonisolated func contentMargins(_ length: CGFloat, for placement: ContentMarginPlacement = .automatic) -> some View {
        margins(.all, EdgeInsets(top: length, leading: length, bottom: length, trailing: length), placement)
    }
    public nonisolated func contentMargins(_ edges: Edge.Set = .all, _ insets: EdgeInsets, for placement: ContentMarginPlacement = .automatic) -> some View {
        margins(edges, insets, placement)
    }
    public nonisolated func contentMargins(_ edges: Edge.Set = .all, _ length: CGFloat?, for placement: ContentMarginPlacement = .automatic) -> some View {
        margins(edges, length.map { EdgeInsets(top: $0, leading: $0, bottom: $0, trailing: $0) }, placement)
    }
}

// MARK: - Styles

public struct DefaultListStyle: ListStyle {
    public init() {}
}

public struct InsetListStyle: ListStyle {
    public init() {}
}

public struct SidebarListStyle: ListStyle {
    public init() {}
}

extension ListStyle where Self == DefaultListStyle {
    public static var automatic: DefaultListStyle { DefaultListStyle() }
}

extension ListStyle where Self == InsetListStyle {
    public static var inset: InsetListStyle { InsetListStyle() }
}

extension ListStyle where Self == SidebarListStyle {
    public static var sidebar: SidebarListStyle { SidebarListStyle() }
}

internal func listAppearance<Style: ListStyle>(_ style: Style) -> ListAppearance {
    switch style {
    case is InsetGroupedListStyle, is DefaultListStyle, is SidebarListStyle: .insetGrouped
    case is GroupedListStyle: .grouped
    case is PlainListStyle: .plain
    case is InsetListStyle: .inset
    default: nashiUnimplemented("View.listStyle(_:)")
    }
}

// MARK: - Offsets

extension MutableCollection {
    public mutating func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        let elements = Array(self)
        guard destination >= 0, destination <= elements.count, source.allSatisfy({ $0 >= 0 && $0 < elements.count }) else {
            fatalError("move(fromOffsets:toOffset:) with an offset out of range")
        }
        var result = elements.enumerated().filter { !source.contains($0.offset) }.map(\.element)
        result.insert(contentsOf: source.map { elements[$0] }, at: destination - source.count(in: 0..<destination))
        var index = startIndex
        for element in result {
            self[index] = element
            formIndex(after: &index)
        }
    }
}

extension RangeReplaceableCollection where Self: MutableCollection {
    public mutating func remove(atOffsets offsets: IndexSet) {
        let elements = Array(self)
        guard offsets.allSatisfy({ $0 >= 0 && $0 < elements.count }) else {
            fatalError("remove(atOffsets:) with an offset out of range")
        }
        let kept = elements.enumerated().filter { !offsets.contains($0.offset) }.map(\.element)
        var index = startIndex
        for element in kept {
            self[index] = element
            formIndex(after: &index)
        }
        removeSubrange(index...)
    }
}

// MARK: - The list's geometry

/// The kind of thing a list lays out in a box of its own.
internal enum ListBoxKind {
    case row, header, footer
}

/// The space around the content of a row, header or footer.
internal struct ListBox {
    let top: CGFloat
    let leading: CGFloat
    let bottom: CGFloat
    let trailing: CGFloat
    let least: CGFloat

    init(_ kind: ListBoxKind, _ written: ListInsets, appearance: ListAppearance) {
        // A plain list's footer is laid out as a row.
        let kind = kind == .footer && appearance == .plain ? .row : kind
        let edge: (CGFloat, CGFloat, CGFloat) = switch kind {
        case .row: (15, 15, 52)
        case .header: (10, 10, 28)
        case .footer: (8, 6, 28)
        }
        top = (written.top ?? nil) ?? edge.0
        leading = (written.leading ?? nil) ?? 16
        bottom = (written.bottom ?? nil) ?? edge.1
        trailing = (written.trailing ?? nil) ?? 16
        least = edge.2
    }

    func width(in card: CGFloat) -> CGFloat { max(0, card - leading - trailing) }
    func proposal(in card: CGFloat) -> CGSize { CGSize(width: width(in: card), height: max(0, least - top - bottom)) }
    func height(_ content: CGFloat) -> CGFloat { max(least, content + top + bottom) }

    /// The content's frame in a box at `frame`.
    func content(_ size: CGSize, in frame: CGRect, rightToLeft: Bool) -> CGRect {
        let overhang = min(0, (width(in: frame.width) - size.width) / 2)
        let x = rightToLeft ? frame.maxX - leading - overhang - size.width : frame.minX + leading + overhang
        return CGRect(x: x, y: frame.minY + top + (frame.height - top - bottom - size.height) / 2,
                      width: size.width, height: size.height)
    }
}

/// The sides of a list's cards and the space above and below its content.
internal struct ListMargins {
    let left: CGFloat
    let right: CGFloat
    /// The margin the app wrote above the first section and below the last.
    let top: CGFloat?
    let bottom: CGFloat?
    let indicators: UIEdgeInsets

    init(_ environment: EnvironmentValues, appearance: ListAppearance, sides: UIEdgeInsets) {
        let written = environment.listContentMargins
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let content = written[.content] ?? written[.automatic] ?? ContentMarginValues()
        let side: CGFloat = appearance == .insetGrouped ? 16 : 0
        left = sides.left + ((rightToLeft ? content.trailing : content.leading) ?? side)
        right = sides.right + ((rightToLeft ? content.leading : content.trailing) ?? side)
        top = content.top
        bottom = content.bottom.map { max(0, $0) }
        let marks = written[.indicators] ?? written[.automatic] ?? ContentMarginValues()
        indicators = UIEdgeInsets(top: marks.top ?? 0, left: (rightToLeft ? marks.trailing : marks.leading) ?? 0,
                                  bottom: marks.bottom ?? 0, right: (rightToLeft ? marks.leading : marks.trailing) ?? 0)
    }
}

/// A separator line, and whether it starts where the row's first text does.
internal struct ListLine {
    var rect: CGRect
    var tint: Color?
    var followsText: Bool
}

/// The separators of one section: between its rows, and above the first and below the last.
internal struct ListSeparators {
    let appearance: ListAppearance
    /// The list's cards reach its sides, so it draws its lines as the grouped style does.
    let square: Bool
    let inner: ClosedRange<CGFloat>
    let card: ClosedRange<CGFloat>
    let width: CGFloat

    private func line(_ x: ClosedRange<CGFloat>, _ y: CGFloat, _ tint: Color??, followsText: Bool = false) -> ListLine {
        ListLine(rect: CGRect(x: x.lowerBound, y: y, width: x.upperBound - x.lowerBound, height: 1),
                 tint: tint ?? nil, followsText: followsText)
    }

    /// The line at the top of the first row, which starts at `y`.
    func above(_ row: ListRowTraits, at y: CGFloat) -> ListLine? {
        let full = appearance == .grouped || square
        if full ? row.topSeparator == .hidden : row.topSeparator != .visible { return nil }
        let x = full ? 0...width : appearance == .insetGrouped ? card : inner
        return line(x, y, row.topTint)
    }

    /// The line between two rows, which ends at `y`. The upper row's word comes first.
    func between(_ upper: ListRowTraits, _ lower: ListRowTraits, endingAt y: CGFloat) -> ListLine? {
        let visibility = upper.bottomSeparator.flatMap { $0 == .automatic ? nil : $0 } ?? lower.topSeparator
        if visibility == .hidden { return nil }
        return line(inner, y - 1, upper.bottomTint ?? lower.topTint, followsText: true)
    }

    /// The line at the bottom of the last row, which ends at `y`.
    func below(_ row: ListRowTraits, endingAt y: CGFloat, footer: Bool) -> ListLine? {
        let full = appearance == .grouped || square
        let asked = row.bottomSeparator == .visible
        let drawn = switch appearance {
        case .grouped: true
        case .plain: true
        case .inset: !footer || asked
        case .insetGrouped: square || asked
        }
        if !drawn || row.bottomSeparator == .hidden { return nil }
        let x = full ? 0...width : appearance == .insetGrouped ? card : inner
        return line(x, y - 1, row.bottomTint, followsText: appearance == .plain)
    }
}

// MARK: - Sections and their places

internal struct ListSection {
    let header: ViewLayout?
    let rows: [ViewLayout]
    let footer: ViewLayout?
}

/// The list's entries as sections: rows outside a `Section` make one without header or footer.
@MainActor internal func listSections(_ entries: [ListEntry]) -> [ListSection] {
    var sections: [ListSection] = []
    var pending: [ViewLayout] = []
    func flush() {
        if !pending.isEmpty { sections.append(ListSection(header: nil, rows: pending, footer: nil)); pending = [] }
    }
    func collect(_ entries: [ListEntry]) {
        for entry in entries {
            switch entry {
            case let .row(row): pending.append(row)
            case let .section(header, rows):
                flush()
                var sectionRows: [ViewLayout] = []
                var footer: ViewLayout?
                func appendRows(_ entries: [ListEntry]) {
                    for item in entries {
                        switch item {
                        case let .row(row): sectionRows.append(row)
                        case let .section(header, children):
                            if header.count > 0 { sectionRows.append(header) }
                            appendRows(children)
                        case let .footer(layout): footer = layout
                        }
                    }
                }
                appendRows(rows)
                if header.count > 0 || !sectionRows.isEmpty || footer != nil {
                    sections.append(ListSection(header: header.count > 0 ? header : nil, rows: sectionRows, footer: footer))
                }
            case let .footer(layout):
                flush()
                sections.append(ListSection(header: nil, rows: [], footer: layout))
            }
        }
        flush()
    }
    collect(entries)
    return sections
}

/// What a list's style, margins and scroll background make of one layout of it.
@MainActor internal struct ListPaint {
    let appearance: ListAppearance
    let margins: ListMargins
    let cardWidth: CGFloat
    let rightToLeft: Bool
    let hidesFill: Bool
    /// Behind the sections, and behind each row without a background of its own.
    let fill: UIColor
    private let rowColor: UIColor
    let separators: ListSeparators

    /// A plain or inset list has no cards apart from its ground.
    var flat: Bool { appearance == .plain || appearance == .inset }
    var clipsCards: Bool { appearance == .insetGrouped && !separators.square }

    init(_ environment: EnvironmentValues, appearance: ListAppearance, width: CGFloat, sides: UIEdgeInsets = .zero) {
        self.appearance = appearance
        margins = ListMargins(environment, appearance: appearance, sides: sides)
        cardWidth = max(0, width - margins.left - margins.right)
        rightToLeft = environment.layoutDirection == .rightToLeft
        hidesFill = environment.scrollContentBackgroundVisibility == .hidden
        let flat = appearance == .plain || appearance == .inset
        fill = environment.resolved(flat ? .systemBackground : .systemGroupedBackground)
        rowColor = environment.resolved(flat ? .systemBackground : .secondarySystemGroupedBackground)
        let leading = margins.left + 16
        separators = ListSeparators(appearance: appearance,
                                    square: appearance == .insetGrouped && margins.left == 0 && margins.right == 0,
                                    inner: leading...leading + max(0, cardWidth - 32),
                                    card: margins.left...margins.left + cardWidth, width: width)
    }

    /// The fill of each section, which reaches far past the first and last.
    func sectionFills(_ starts: [CGFloat], height: CGFloat, viewport: CGSize) -> [CGRect] {
        guard !hidesFill else { return [] }
        return starts.indices.map { index in
            let start = index == 0 ? -2 * viewport.height : starts[index]
            let end = index + 1 < starts.count ? starts[index + 1] : height + 2 * viewport.height
            return CGRect(x: -16, y: start, width: viewport.width + 32, height: end - start)
        }
    }

    /// Fills a row's card, or cuts to it the background the app gives the row.
    func fill(_ backing: UIView, behind traits: ListRowTraits) {
        if (traits.background ?? nil) == nil {
            let card = UIView(frame: backing.bounds)
            card.backgroundColor = rowColor
            backing.addSubview(card)
        } else {
            backing.clipsToBounds = true
        }
    }

    /// The separators to draw. `textEdges` has the leading edge of the first text above each line, by the line's top.
    func lines(_ lines: [ListLine], in visible: CGRect, textEdges: [CGFloat: CGFloat],
               environment: EnvironmentValues) -> [(rect: CGRect, color: UIColor)] {
        let color = environment.resolved(.separator)
        return lines.filter { $0.rect.intersects(visible) }.map { separator in
            // The inter-row separator follows the first text's leading edge;
            // rows without text keep the default inset. Section boundaries span the list.
            var line = separator.rect
            if separator.followsText, let edge = textEdges[line.minY], edge.isFinite {
                let aligned = min(line.maxX, max(line.minX, edge))
                if rightToLeft {
                    line.size.width = aligned - line.minX
                } else {
                    let end = line.maxX
                    line.origin.x = aligned
                    line.size.width = end - aligned
                }
            }
            return (line, separator.tint.map { environment.resolved($0.uiColor) } ?? color)
        }
    }
}

/// Where one layout puts a list's rows, headers, footers and lines.
@MainActor internal struct ListPlacement {
    var rows: [ListCell] = []
    var headers: [ListCell] = []
    var footers: [ListCell] = []
    var lines: [ListLine] = []
    /// The top of each section.
    var starts: [CGFloat] = []
    var dataFrames: [ObjectIdentifier: CGRect] = [:]
    var deferredUpdates: [[() -> Void]] = []
    /// The height of the list's content.
    var height: CGFloat = 0
}

extension ListEditingScrollContainer {
    /// The places of the sections' boxes, building the deferred ones that come into sight.
    func place(_ sections: [ListSection], style: ListPaint, engine: ViewEngine, viewport: CGSize, top: CGFloat,
               remeasureRows: Bool, previousViewportEnd: CGFloat?, additionalPrefetch: CGFloat) -> ListPlacement {
        let scroll = self
        let appearance = style.appearance, margins = style.margins, cardWidth = style.cardWidth
        let flat = style.flat, rtl = style.rightToLeft, separators = style.separators
        let plain = appearance == .plain
        let scale = UIScreen.main.scale
        func ceilPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
        func rowHeight(_ box: ListBox, _ size: CGSize) -> CGFloat {
            (box.height(size.height) / (1 / scale)).rounded(.up) / scale
        }
        func alignPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        @MainActor func contentSize(_ layout: ViewLayout, proposal: CGSize) -> CGSize {
            let offered = layout.size(proposal)
            let intrinsic = layout.size(CGSize(width: proposal.width, height: CGFloat.nan))
            return intrinsic.height > offered.height ? intrinsic : offered
        }
        var placed = ListPlacement()
        var editable: [ListRowEditor.Row] = []
        let offset = scroll.hasLaidOut ? scroll.contentOffset.y : -top
        let viewportEnd = offset + viewport.height
        let turnPrefetchEnd = previousViewportEnd.map { $0 + viewport.height / 2 + additionalPrefetch }
        // A finger's drag has cells made ahead of it, three quarters of the list's height far (List memo, "Cells").
        let ahead = viewport.height * 0.75
        let cellsStart = scroll.fingerTravel < 0 ? offset - ahead : offset
        let cellsEnd = scroll.fingerTravel > 0 ? viewportEnd + ahead : viewportEnd
        scroll.fingerTravel = 0
        var y: CGFloat = margins.top ?? 0
        var turnPrefetchGrowth: CGFloat = 0
        var headerGrowth: CGFloat = 0
        var sectionHeaderGrowth: CGFloat = 0
        // A header or a footer: its box from `y` on, unless it is out of sight and not yet built.
        @MainActor func placeBox(_ entry: ViewLayout, _ kind: ListBoxKind, always: Bool) -> ListCell? {
            var layout = entry
            var size: CGSize
            if let deferred = entry.deferredRow {
                let boxNode = deferred.node
                let estimate = boxNode.listMeasuredSize ?? .zero
                let box = ListBox(kind, entry.listTraits.insets, appearance: appearance)
                let unmeasured = kind == .footer && plain ? box.least : ceilPixel(17.5)
                let estimatedHeight = boxNode.listMeasuredSize == nil ? unmeasured : ceilPixel(box.height(estimate.height))
                if y < viewportEnd && (always || y + estimatedHeight > offset) {
                    let position = engine.updatePosition
                    let prior = engine.isBuildingList
                    engine.isBuildingList = true
                    layout = deferred.build()
                    engine.isBuildingList = prior
                    layout.rowIdentity = entry.rowIdentity
                    layout.listTraits.fill(entry.listTraits)
                    placed.deferredUpdates.append(engine.takeUpdates(from: position))
                    let built = ListBox(kind, layout.listTraits.insets, appearance: appearance)
                    size = contentSize(layout, proposal: built.proposal(in: cardWidth))
                    if boxNode.listMeasuredSize == nil && kind == .header {
                        sectionHeaderGrowth = max(0, ceilPixel(built.height(size.height)) - estimatedHeight)
                        headerGrowth += sectionHeaderGrowth
                    }
                    boxNode.listMeasuredSize = size
                } else {
                    y += estimatedHeight
                    return nil
                }
            } else {
                let box = ListBox(kind, entry.listTraits.insets, appearance: appearance)
                size = contentSize(entry, proposal: box.proposal(in: cardWidth))
            }
            let box = ListBox(kind, layout.listTraits.insets, appearance: appearance)
            let height = ceilPixel(box.height(size.height))
            let frame = CGRect(x: margins.left, y: alignPixel(y), width: cardWidth, height: height)
            y += height
            return ListCell(layout: layout, frame: frame, content: box.content(size, in: frame, rightToLeft: rtl))
        }
        @MainActor func realize(_ entry: ViewLayout, _ deferred: ListDeferredRow) -> ViewLayout {
            let position = engine.updatePosition
            let prior = engine.isBuildingList
            engine.isBuildingList = true
            var row = deferred.build()
            engine.isBuildingList = prior
            row.rowIdentity = entry.rowIdentity
            row.listTraits.fill(entry.listTraits)
            placed.deferredUpdates.append(engine.takeUpdates(from: position))
            return row
        }
        for (index, section) in sections.enumerated() {
            sectionHeaderGrowth = 0
            // A header stands in place of the space above a section, a footer of the space below.
            if flat {
                if section.header != nil { y += 22 }
            } else {
                if index > 0 && sections[index - 1].footer == nil { y += 17.5 }
                if section.header == nil {
                    if index > 0 {
                        y += 17.5
                    } else if margins.top == nil && engine.navigationRegion?.hasLargeTitle != true {
                        y += 35
                    }
                }
            }
            placed.starts.append(alignPixel(y))
            // The rows surely in sight are built before their header (SwiftUI/ListStyling, "Order of building").
            var early: [Int: ViewLayout] = [:]
            if let header = section.header, header.deferredRow != nil {
                // A row is surely in sight if it is under a header as low as 28 and as high as 52.
                var next = y
                for (rowIndex, entry) in section.rows.enumerated() {
                    guard let deferred = entry.deferredRow else { break }
                    var box = ListBox(.row, entry.listTraits.insets, appearance: appearance)
                    var size = deferred.node.listMeasuredSize ?? box.proposal(in: cardWidth)
                    if next + 52 >= viewportEnd { break }
                    if next + 28 + box.height(size.height) > offset {
                        let row = realize(entry, deferred)
                        early[rowIndex] = row
                        box = ListBox(.row, row.listTraits.insets, appearance: appearance)
                        size = contentSize(row, proposal: box.proposal(in: cardWidth))
                    }
                    next += rowHeight(box, size)
                }
            }
            var headerCell: ListCell?
            if let header = section.header { headerCell = placeBox(header, .header, always: flat) }
            var last: ListRowTraits?
            for (rowIndex, entry) in section.rows.enumerated() {
                var row = entry
                var box = ListBox(.row, entry.listTraits.insets, appearance: appearance)
                var size: CGSize
                var previousHeight: CGFloat?
                let retainedDuringTurn = entry.rowIdentity.map { scroll.rowsRetainedDuringTurn.contains($0) } ?? false
                if let deferred = entry.deferredRow {
                    let rowNode = deferred.node
                    let estimate = rowNode.listMeasuredSize ?? box.proposal(in: cardWidth)
                    let estimatedHeight = rowHeight(box, estimate)
                    previousHeight = estimatedHeight
                    if early[rowIndex] != nil || y < viewportEnd && y + estimatedHeight > offset {
                        row = early[rowIndex] ?? realize(entry, deferred)
                        box = ListBox(.row, row.listTraits.insets, appearance: appearance)
                        size = contentSize(row, proposal: box.proposal(in: cardWidth))
                        rowNode.listMeasuredSize = size
                        rowNode.listRowVisible = true
                    } else {
                        if !retainedDuringTurn {
                            if rowNode.listRowVisible { rowNode.leaveListViewport() }
                            rowNode.listRowVisible = false
                        }
                        let crossedByHeader = y >= viewportEnd && y - headerGrowth < viewportEnd
                        let withinTurnPrefetch = turnPrefetchEnd.map { y - turnPrefetchGrowth < $0 } ?? false
                        let wasMeasured = rowNode.listMeasuredSize != nil
                        if wasMeasured ? remeasureRows : crossedByHeader || withinTurnPrefetch {
                            let prior = engine.isBuildingList
                            engine.isBuildingList = true
                            size = engine.measuringRows {
                                let measured = deferred.build()
                                box = ListBox(.row, measured.listTraits.insets, appearance: appearance)
                                return contentSize(measured, proposal: box.proposal(in: cardWidth))
                            }
                            engine.isBuildingList = prior
                            rowNode.listMeasuredSize = size
                            // The prefetched backing keeps its estimated geometry
                            // until it is laid out in the visible viewport.
                            let growth = scroll.hasLaidOut ? headerGrowth : sectionHeaderGrowth
                            if !wasMeasured && crossedByHeader {
                                rowNode.listMeasuredFrame = CGRect(x: margins.left, y: alignPixel(y - growth),
                                    width: cardWidth, height: estimatedHeight)
                            }
                        } else {
                            size = estimate
                        }
                        if let end = previousViewportEnd, y >= viewportEnd, y < end,
                           rowNode.listMeasuredSize != nil, let id = entry.rowIdentity {
                            scroll.rowsRetainedDuringTurn.insert(id)
                            rowNode.listMeasuredFrame = CGRect(x: margins.left, y: alignPixel(y),
                                                               width: cardWidth, height: rowHeight(box, size))
                        }
                    }
                } else {
                    size = contentSize(row, proposal: box.proposal(in: cardWidth))
                }
                let height = rowHeight(box, size)
                if turnPrefetchEnd != nil, let previousHeight {
                    turnPrefetchGrowth += height - previousHeight
                }
                let frame = CGRect(x: margins.left, y: alignPixel(y), width: cardWidth, height: height)
                var corners: UIRectCorner = []
                if rowIndex == 0 { corners.formUnion([.topLeft, .topRight]) }
                if rowIndex == section.rows.count - 1 { corners.formUnion([.bottomLeft, .bottomRight]) }
                if let id = entry.rowIdentity { placed.dataFrames[id] = frame }
                let traits = row.listTraits
                if let id = entry.rowIdentity { editable.append(ListRowEditor.Row(id: id, frame: frame, traits: traits)) }
                let reached = y < cellsEnd && y + height > cellsStart
                if row.deferredRow == nil {
                    entry.deferredRow?.node.listMeasuredFrame = frame
                    // A row built with the list has no cell until it has been in sight or ahead of a finger, and
                    // keeps it then (List memo, "Cells").
                    if entry.deferredRow != nil || reached
                        || entry.rowIdentity.map({ scroll.backingFrames[$0] != nil }) == true {
                        placed.rows.append(ListCell(layout: row, frame: frame, content: box.content(size, in: frame, rightToLeft: rtl), corners: corners))
                    }
                } else if let node = row.deferredRow?.node {
                    if reached && node.listMeasuredFrame == nil { node.listMeasuredFrame = frame }
                    if let cached = node.listMeasuredFrame {
                        let backing = retainedDuringTurn ? frame : cached
                        placed.rows.append(ListCell(layout: row, frame: backing, content: .zero, corners: corners))
                    }
                }
                if let line = last.map({ separators.between($0, traits, endingAt: alignPixel(y)) })
                    ?? separators.above(traits, at: alignPixel(y)) { placed.lines.append(line) }
                last = traits
                y += height
            }
            if let last, let line = separators.below(last, endingAt: alignPixel(y), footer: section.footer != nil) {
                placed.lines.append(line)
            }
            if let footer = section.footer, let cell = placeBox(footer, .footer, always: false) {
                if plain { placed.rows.append(cell) } else { placed.footers.append(cell) }
            }
            if var cell = headerCell {
                if flat {
                    // A plain or inset list's header stays at the top while its section is under it.
                    let pinned = max(cell.frame.minY, min(offset + top, alignPixel(y) - cell.frame.height))
                    let moved = pinned - cell.frame.minY
                    cell = ListCell(layout: cell.layout, frame: cell.frame.offsetBy(dx: 0, dy: moved),
                                    content: cell.content.offsetBy(dx: 0, dy: moved))
                }
                placed.headers.append(cell)
            }
        }
        scroll.editor.rows = editable
        scroll.editor.rightToLeft = rtl
        let below = margins.bottom ?? (flat || sections.last?.footer != nil ? 0 : 20)
        placed.height = sections.isEmpty ? 0 : y + below
        return placed
    }
}

// MARK: - The swipe and the drag of a row

// Internal Swift ABI entry point defined in UIKit/UILabel.swift.
@_silgen_name("_NashiMakeDrawnLabel")
@MainActor private func nashiMakeDrawnLabel(_ frame: CGRect) -> UILabel

/// The state of a list's rows that a finger moves: docs/spec/SwiftUI/ListStyling.md, "The swipe and the drag".
@MainActor internal final class ListRowEditor {
    struct Row {
        let id: ObjectIdentifier
        /// In the list's content.
        let frame: CGRect
        let traits: ListRowTraits
    }

    static let buttonWidth: CGFloat = 74
    private static let slop: CGFloat = 10
    private static let hold: TimeInterval = 0.5

    var rows: [Row] = []
    var rightToLeft = false
    /// The row whose delete button shows, and how far it has moved toward its leading edge.
    private(set) var swiped: (id: ObjectIdentifier, distance: CGFloat)?
    /// The row under a finger that carries it, and how far it has moved down.
    private(set) var lifted: (id: ObjectIdentifier, distance: CGFloat)?

    private enum Gesture {
        case undecided, swipe(CGFloat), drag, closing
    }
    private var finger: (row: Row, start: CGPoint, time: TimeInterval, gesture: Gesture, touch: UITouch)?

    /// The view that a finger on a row with an action is given to: a redraw replaces the row's own views, and the
    /// finger has to stay with the list.
    func keeping(_ hit: UIView?, at point: CGPoint, list: UIView) -> UIView? {
        guard let hit, !(hit is UIControl),
              swiped != nil || rows.contains(where: { $0.frame.contains(point) && ($0.traits.delete != nil || $0.traits.move != nil) })
        else { return hit }
        return list
    }

    private func held(since time: TimeInterval, now: TimeInterval) -> Bool { now - time >= Self.hold }

    /// Whether the finger down on the list had stayed long enough on a row that can move when it last did something.
    func keepsTouch() -> Bool {
        guard let finger, finger.row.traits.move != nil else { return false }
        if case .drag = finger.gesture { return true }
        return held(since: finger.time, now: finger.touch.timestamp)
    }

    /// Returns whether the touch is the editor's alone.
    func began(_ touch: UITouch, at point: CGPoint) -> Bool {
        finger = nil
        let row = rows.first { $0.frame.contains(point) }
        if let swiped {
            let open = rows.first { $0.id == swiped.id }
            if let open { finger = (open, point, touch.timestamp, .closing, touch) }
            if open != nil { return true }
            self.swiped = nil
        }
        if let row, row.traits.delete != nil || row.traits.move != nil { finger = (row, point, touch.timestamp, .undecided, touch) }
        return false
    }

    /// Returns whether the editor has taken the touch, and whether it did so just now.
    func moved(to point: CGPoint, time: TimeInterval) -> (taken: Bool, first: Bool) {
        guard var current = finger else { return (false, false) }
        let across = point.x - current.start.x, along = point.y - current.start.y
        var first = false
        if case .undecided = current.gesture {
            guard hypot(across, along) >= Self.slop else { return (false, false) }
            if current.row.traits.move != nil && held(since: current.time, now: time) {
                current.gesture = .drag
            } else if current.row.traits.delete != nil && abs(across) > abs(along) {
                current.gesture = .swipe(0)
            } else {
                finger = nil
                return (false, false)
            }
            first = true
        }
        let towardLeading = rightToLeft ? across : -across
        switch current.gesture {
        case .swipe(let from):
            swiped = (current.row.id, min(current.row.frame.width, max(0, from + towardLeading)))
        case .drag:
            lifted = (current.row.id, along)
        case .closing:
            if hypot(across, along) >= Self.slop, let swiped {
                current.gesture = .swipe(swiped.distance)
                current.start = point
            }
        case .undecided:
            break
        }
        finger = current
        return (true, first)
    }

    /// Returns whether the touch was the editor's, and the app's action that it asks for.
    func ended(at point: CGPoint, time: TimeInterval) -> (taken: Bool, action: (() -> Void)?) {
        _ = moved(to: point, time: time)
        guard let current = finger else { return (false, nil) }
        finger = nil
        let row = current.row
        switch current.gesture {
        case .undecided:
            return (false, nil)
        case .closing:
            let distance = swiped?.distance ?? 0
            let button = CGRect(x: rightToLeft ? row.frame.minX : row.frame.maxX - distance, y: row.frame.minY,
                                width: distance, height: row.frame.height)
            swiped = nil
            return (true, button.contains(point) ? delete(row) : nil)
        case .swipe:
            let distance = swiped?.distance ?? 0
            if distance > row.frame.width / 2 {
                swiped = nil
                return (true, delete(row))
            }
            swiped = distance > Self.buttonWidth / 2 ? (row.id, Self.buttonWidth) : nil
            return (true, nil)
        case .drag:
            lifted = nil
            guard let action = row.traits.move else { return (true, nil) }
            let group = rows.filter { $0.traits.moveGroup == row.traits.moveGroup && $0.traits.move != nil }
            guard let target = group.first(where: { point.y < $0.frame.maxY }) ?? group.last else { return (true, nil) }
            let from = row.traits.moveOffset, to = target.traits.moveOffset
            if from == to { return (true, nil) }
            return (true, { action(IndexSet(integer: from), to > from ? to + 1 : to) })
        }
    }

    private func delete(_ row: Row) -> (() -> Void)? {
        guard let action = row.traits.delete else { return nil }
        let offset = row.traits.deleteOffset
        return { action(IndexSet(integer: offset)) }
    }

    func cancelled() {
        finger = nil
        lifted = nil
        swiped = nil
    }

    /// Moves the row's drawing as far as the finger has taken it. Returns whether the finger carries the row.
    func move(_ id: ObjectIdentifier, container: UIView, parts: [UIView?]) -> Bool {
        if let swiped, swiped.id == id {
            for part in parts { part?.frame.origin.x += rightToLeft ? swiped.distance : -swiped.distance }
            container.clipsToBounds = true
            container.addSubview(Self.button(for: swiped.distance, in: container.bounds.size, rightToLeft: rightToLeft))
        }
        guard let lifted, lifted.id == id else { return false }
        container.frame.origin.y += lifted.distance
        return true
    }

    /// The red button in the space a swiped row has left.
    static func button(for distance: CGFloat, in size: CGSize, rightToLeft: Bool) -> UIView {
        let button = UIView(frame: CGRect(x: rightToLeft ? 0 : size.width - distance, y: 0,
                                          width: distance, height: size.height))
        button.backgroundColor = .systemRed
        button.clipsToBounds = true
        let font = UIFont.systemFont(ofSize: 17)
        let title = "Delete"
        let text = (title as NSString).size(withAttributes: [.font: font])
        let label = nashiMakeDrawnLabel(CGRect(x: (max(distance, buttonWidth) - text.width) / 2,
            y: (size.height - text.height) / 2, width: text.width, height: text.height))
        label.text = title
        label.textColor = .white
        label.backgroundColor = .clear
        label.font = font
        button.addSubview(label)
        return button
    }
}

// MARK: - The list's scroll view

/// A list's scroll view, which takes the finger on a row with an action.
@MainActor internal final class ListEditingScrollContainer: ListScrollContainer {
    let editor = ListRowEditor()

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        editor.keeping(super.hitTest(point, with: event), at: point, list: self)
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first, editor.began(touch, at: touch.location(in: self)) { return }
        super.touchesBegan(touches, with: event)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !editorMoves(touches, with: event) { super.touchesMoved(touches, with: event) }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !editorEnds(touches, with: event) { super.touchesEnded(touches, with: event) }
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        editor.cancelled()
        super.touchesCancelled(touches, with: event)
    }
    override func touchesShouldCancel(in view: UIView) -> Bool {
        !editor.keepsTouch() && super.touchesShouldCancel(in: view)
    }

    /// Draws a row's background in the place of its card. `parent` is the row's backing; a header has none.
    func drawBackground(_ traits: ListRowTraits, engine: ViewEngine, in parent: UIView?, frame: CGRect) -> Preferences {
        guard let parent, let layout = traits.backgroundLayout?.layout else { return [:] }
        let size = layout.size(frame.size)
        let previous = engine.drawingView
        engine.drawingView = parent
        defer { engine.drawingView = previous }
        return layout.render(in: CGRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2,
                                        width: size.width, height: size.height))
    }

    /// Moves a drawn row with the finger on it. Returns the row's view if the finger carries it.
    func carry(_ row: ViewLayout, _ container: UIView, parts: [UIView?]) -> UIView? {
        guard let id = row.rowIdentity, editor.move(id, container: container, parts: parts) else { return nil }
        return container
    }

    /// Whether the editor has taken the touch, so that the list's content gets no more of it.
    func editorMoves(_ touches: Set<UITouch>, with event: UIEvent?) -> Bool {
        guard let touch = touches.first else { return false }
        let moved = editor.moved(to: touch.location(in: self), time: touch.timestamp)
        if moved.first { next?.touchesCancelled(touches, with: event) }
        if moved.taken { engine?.invalidate() }
        return moved.taken
    }

    func editorEnds(_ touches: Set<UITouch>, with event: UIEvent?) -> Bool {
        guard let touch = touches.first else { return false }
        let ended = editor.ended(at: touch.location(in: self), time: touch.timestamp)
        guard ended.taken else { return false }
        next?.touchesCancelled(touches, with: event)
        engine?.invalidate()
        ended.action?()
        return true
    }
}

// MARK: - The text of a header or footer

extension EnvironmentValues {
    /// A list's header and footer start one label level below other content.
    var listLabelLevel: Int { self[ListHeaderKey.self] || self[ListFooterKey.self] != nil ? 1 : 0 }
    /// The font of a text that no font is written for.
    var listDefaultFont: Font {
        if self[ListHeaderKey.self] { return .headline }
        guard let footer = self[ListFooterKey.self] else { return .body }
        return footer == .plain ? .body : .footnote
    }
}
