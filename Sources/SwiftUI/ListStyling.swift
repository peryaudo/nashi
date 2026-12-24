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
                let prior = engine.isBuildingList
                engine.isBuildingList = false
                result.backgroundLayout = ListBackground(engine.build(view, node: backgrounds.child(offset),
                    environment: environment, revision: revision))
                engine.isBuildingList = prior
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

    init(_ environment: EnvironmentValues, appearance: ListAppearance) {
        let written = environment.listContentMargins
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let content = written[.content] ?? written[.automatic] ?? ContentMarginValues()
        let side: CGFloat = appearance == .insetGrouped ? 16 : 0
        left = (rightToLeft ? content.trailing : content.leading) ?? side
        right = (rightToLeft ? content.leading : content.trailing) ?? side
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

extension ListScrollContainer {
    /// Draws a row's background in the place of its card.
    @MainActor func drawBackground(_ traits: ListRowTraits, engine: ViewEngine, in parent: UIView, frame: CGRect) -> Preferences {
        guard let layout = traits.backgroundLayout?.layout else { return [:] }
        let size = layout.size(frame.size)
        let previous = engine.drawingView
        engine.drawingView = parent
        defer { engine.drawingView = previous }
        return layout.render(in: CGRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2,
                                        width: size.width, height: size.height))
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
    private var finger: (row: Row, start: CGPoint, time: TimeInterval, gesture: Gesture)?

    /// The view that a finger on a row with an action is given to: a redraw replaces the row's own views, and the
    /// finger has to stay with the list.
    func keeping(_ hit: UIView?, at point: CGPoint, list: UIView) -> UIView? {
        guard let hit, !(hit is UIControl),
              swiped != nil || rows.contains(where: { $0.frame.contains(point) && ($0.traits.delete != nil || $0.traits.move != nil) })
        else { return hit }
        return list
    }

    private func held(since time: TimeInterval, now: TimeInterval) -> Bool { now - time >= Self.hold }

    /// Whether the finger down on the list has stayed long enough on a row that can move.
    func keepsTouch() -> Bool {
        guard let finger, finger.row.traits.move != nil else { return false }
        if case .drag = finger.gesture { return true }
        return held(since: finger.time, now: ProcessInfo.processInfo.systemUptime)
    }

    /// Returns whether the touch is the editor's alone.
    func began(at point: CGPoint, time: TimeInterval) -> Bool {
        finger = nil
        let row = rows.first { $0.frame.contains(point) }
        if let swiped {
            let open = rows.first { $0.id == swiped.id }
            if let open { finger = (open, point, time, .closing) }
            if open != nil { return true }
            self.swiped = nil
        }
        if let row, row.traits.delete != nil || row.traits.move != nil { finger = (row, point, time, .undecided) }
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

extension ListScrollContainer {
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
