// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

@MainActor internal protocol ListSectionView {}
extension Section: ListSectionView {}

@MainActor internal protocol ListConditionalSection {}
extension Optional: ListConditionalSection where Wrapped: ListSectionView {}

@MainActor private protocol SingleListRow {}
extension Color: SingleListRow {}
extension Menu: SingleListRow {}
extension NavigationLink: SingleListRow {}
extension Text: SingleListRow {}
extension Rectangle: SingleListRow {}
extension Image: SingleListRow {}
extension Label: SingleListRow {}
extension Spacer: SingleListRow {}
extension Divider: SingleListRow {}
extension HStack: SingleListRow {}
extension VStack: SingleListRow {}
extension LazyVStack: SingleListRow {}
extension ZStack: SingleListRow {}
extension GeometryReader: SingleListRow {}
extension TimelineView: SingleListRow {}

@MainActor private protocol ListRowWrapper {
    associatedtype WrappedRow: View
    static var wrapsSingleRow: Bool { get }
}

private extension ListRowWrapper {
    static var wrapsSingleRow: Bool { singleListRowType(WrappedRow.self) }
}

extension PreferenceView: ListRowWrapper { typealias WrappedRow = Content }
extension PreferenceObserver: ListRowWrapper { typealias WrappedRow = Content }
extension EnvironmentView: ListRowWrapper { typealias WrappedRow = Content }
extension EnvironmentValueView: ListRowWrapper { typealias WrappedRow = Content }
extension LayoutModifierView: ListRowWrapper { typealias WrappedRow = Content }
extension LayeredLayoutView: ListRowWrapper { typealias WrappedRow = Content }
extension StyleLayoutView: ListRowWrapper { typealias WrappedRow = Content }
extension AppearanceView: ListRowWrapper { typealias WrappedRow = Content }
extension TaskView: ListRowWrapper { typealias WrappedRow = Content }
extension ChangeView: ListRowWrapper { typealias WrappedRow = Content }
extension ReceiveView: ListRowWrapper { typealias WrappedRow = Content }
extension TapLayoutView: ListRowWrapper { typealias WrappedRow = Content }
extension BlurLayoutView: ListRowWrapper { typealias WrappedRow = Content }
extension ListTraitView: ListRowWrapper { typealias WrappedRow = Content }
extension ButtonLayout: ListRowWrapper { typealias WrappedRow = Label }
extension ContextMenuView: ListRowWrapper { typealias WrappedRow = Content }

@MainActor internal func singleListRow<V: View>(_ view: V) -> Bool {
    singleListRowType(V.self)
}

@MainActor private func singleListRowType<V: View>(_ type: V.Type) -> Bool {
    if type is any SingleListRow.Type { return true }
    if let wrapper = type as? any ListRowWrapper.Type { return wrapper.wrapsSingleRow }
    if V.Body.self == Never.self { return false }
    return singleListRowType(V.Body.self)
}

@MainActor internal indirect enum ListEntry {
    case row(ViewLayout)
    case section(header: ViewLayout, rows: [ListEntry])
    case footer(ViewLayout)
}

internal enum ListAppearance {
    case insetGrouped, grouped, plain, inset
}

internal enum ListAppearanceKey: EnvironmentKey {
    static let defaultValue = ListAppearance.insetGrouped
}

/// Set for the header of a section in a list, whose text has its own default font and color.
internal enum ListHeaderKey: EnvironmentKey {
    static let defaultValue = false
}

internal nonisolated struct ListStyleView<Content: View, Style: ListStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        environment[ListAppearanceKey.self] = listAppearance(style)
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

@MainActor internal protocol ListHeaderTuple {
    var firstHeader: (any View)? { get }
}
extension TupleView: ListHeaderTuple {
    @MainActor var firstHeader: (any View)? {
        children().first?.view
    }
}

extension Section: LayoutView where Parent: View, Content: View, Footer: View {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let headerNode = node.child(0)
        let header: ViewLayout
        var headerEnvironment = environment
        if engine.isBuildingList || engine.isDiscoveringListRows { headerEnvironment[ListHeaderKey.self] = true }
        if engine.isDiscoveringListRows {
            let value: any View = (self.header as? any ListHeaderTuple)?.firstHeader ?? self.header
            if value is EmptyView {
                header = ViewLayout()
            } else {
                let deferred = ListDeferredRow(node: headerNode) {
                    engine.build(value, node: headerNode, environment: headerEnvironment, revision: revision)
                }
                header = ViewLayout(count: 1, rowIdentity: ObjectIdentifier(headerNode), deferredRow: deferred)
            }
        } else {
            header = engine.build(self.header, node: headerNode, environment: headerEnvironment, revision: revision)
        }
        let contentNode = node.child(1)
        if engine.isBuildingList {
            if let previous = node.updateValue as? Parent, !equal(previous, self.header, structural: true) {
                contentNode.dirty = true
            }
            node.updateValue = self.header
        }
        let content = engine.build(content, node: contentNode, environment: environment, revision: revision)
        let footer = footerLayout(engine: engine, node: node, environment: environment, revision: revision)
        let members = (header.members ?? [header]) + (content.members ?? [content]) + (footer.members ?? [footer])
        var layout = stackLayout(members, axis: false, spacing: nil, alignment: .center, environment: environment)
        layout.members = members.filter { $0.count > 0 }
        layout.listEntries = [.section(header: header, rows: content.rows + (footer.count > 0 ? [.footer(footer)] : []))]
        return layout
    }
}

@MainActor private final class ListDecoration: UIView {}
@MainActor private final class ListRowCell: UIView {}

@MainActor internal class ListScrollContainer: UIScrollView {
    static let scrollingTitleHeight: CGFloat = 52
    var refreshAction: (@Sendable () async -> Void)?
    lazy var refreshPresentation = RefreshIndicatorPresentation()
    /// The insets with a large title expanded, which the offset and the rows are placed against.
    var insets = UIEdgeInsets.zero
    /// The safe area at the sides, which the rows keep clear of and no content inset covers.
    var sideInsets = UIEdgeInsets.zero
    var screenTopClearance: CGFloat = 0
    weak var engine: ViewEngine?
    var hasLaidOut = false
    var installedUnderExpandedTitle = false
    var updating = false
    var indicatorFrame: CGRect?
    var usesScreenIndicatorClearance = false
    /// The part of the top inset that is a large title, which the indicator's track does not leave free.
    var collapsibleTitle: CGFloat = 0
    private var indicatorLayout: (top: CGFloat, bottom: CGFloat, clearance: CGFloat, height: CGFloat, overflows: Bool)?
    var indicatorMargins = UIEdgeInsets.zero
    private var verticalIndicatorInsets = UIEdgeInsets.zero
    override var verticalScrollIndicatorInsets: UIEdgeInsets {
        get { verticalIndicatorInsets }
        set {
            guard newValue != verticalIndicatorInsets else { return }
            verticalIndicatorInsets = newValue
            if indicatorFrame != nil { updateIndicator(for: contentOffset) }
            engine?.requestLayout(of: "List", because: "its vertical indicator insets changed")
        }
    }
    var preferenceOrder: [ObjectIdentifier] = []
    var mountedRowOrder: [ObjectIdentifier] = []
    var backingFrames: [ObjectIdentifier: CGRect] = [:]
    /// What the rows drawn so far hold as views, which their cells keep while they are out of sight.
    var rowViews: [ObjectIdentifier: (views: [UIView], text: TextEntry.Part)] = [:]
    var dataRowOrder: [ObjectIdentifier] = []
    var dataRowFrames: [ObjectIdentifier: CGRect] = [:]
    var visibleRowIDs: Set<ObjectIdentifier> = []
    var rowsRetainedDuringTurn: Set<ObjectIdentifier> = []
    var lastLayoutWasCompact = false
    var scrollRevision = 0
    var hasHadRows = false
    var emptyUnderField: Int?
    var renderedScrollRevision = 0
    var presentsSearch = false
    /// The list's large title scrolls with its rows (NavigationStack memo, "The bar over scrolled content").
    var carriesTitle = false
    private(set) var titleCollapsed = false
    // The top inset an app's offset was set against.
    private var placedTop: CGFloat?

    /// An offset the app left above the top, which a layout under the same inset does not take back.
    var keptOverscroll: CGFloat? {
        carriesTitle && placedTop == insets.top && bounds.origin.y < -insets.top ? bounds.origin.y : nil
    }

    /// A large title that a turn to a compact height took inline stays collapsed after the turn back.
    func turned(compact: Bool) {
        if carriesTitle && compact { titleCollapsed = true }
    }

    /// After a layout the title follows the offset the list was left at, which its own clamps may have moved.
    func settleTitle() {
        guard carriesTitle else { return }
        let offset = bounds.origin
        titleCollapsed = offset.y + insets.top >= Self.scrollingTitleHeight
        // The layout already has the offset that belongs to this title.
        takeUpInsets()
        bounds.origin = offset
    }

    /// The offset moves with the top and left insets, as a scroll view's does when they change.
    func takeUpInsets() {
        let updated = updating
        updating = true
        defer { updating = updated }
        contentSize = CGSize(width: contentSize.width, height: contentSize.height)
    }

    /// A collapsed large title takes its 52 points off the top inset.
    override var adjustedContentInset: UIEdgeInsets {
        var adjusted = insets
        if carriesTitle && titleCollapsed { adjusted.top -= Self.scrollingTitleHeight }
        return adjusted
    }
    override var isScrollEnabled: Bool { get { listScrollsEnabled } set { setListScrollsEnabled(newValue) } }
    // S31: the recorded lists have no content inset, so their safe area is the adjusted inset.
    override var safeAreaInsets: UIEdgeInsets {
        var safe = adjustedContentInset
        safe.left = sideInsets.left
        safe.right = sideInsets.right
        return safe
    }

    override var contentOffset: CGPoint {
        get { bounds.origin }
        set {
            precondition(newValue.x.isFinite && newValue.y.isFinite)
            let scale = UIScreen.main.scale
            var offset = CGPoint(x: (newValue.x * scale).rounded() / scale, y: (newValue.y * scale).rounded() / scale)
            guard offset != bounds.origin else { return }
            var collapses: Bool?
            if !updating && carriesTitle {
                collapses = offset.y + insets.top >= Self.scrollingTitleHeight
                placedTop = insets.top
            }
            bounds.origin = offset
            // The title's 52 points collapse or return with the inset, and the offset moves by as much.
            if let collapses, collapses != titleCollapsed {
                titleCollapsed = collapses
                takeUpInsets()
                offset = bounds.origin
            }
            if !updating {
                scrollRevision += 1
                updateIndicator(for: offset)
                engine?.invalidate()
            }
        }
    }

    var indicatorBottomExclusion: CGFloat {
        // The screen's lower scroll-indicator exclusion is 62 points, including
        // the safe-area inset of 34 points. UIKit/UIScrollView memo S23, S31.
        let inset = insets.bottom + indicatorMargins.bottom
        let clearance = insets.bottom > 0 && usesScreenIndicatorClearance ? max(inset, 62) : inset
        return clearance + verticalIndicatorInsets.bottom
    }

    /// A list under the screen's upper corners keeps the same clearance there, in either orientation.
    var indicatorTopExclusion: CGFloat {
        let inset = adjustedContentInset.top + indicatorMargins.top
        let clearance = usesScreenIndicatorClearance ? max(inset, screenTopClearance) : inset
        return clearance + verticalIndicatorInsets.top
    }

    private var contentOverflows: Bool { contentSize.height + insets.top + insets.bottom > bounds.height }

    /// Rows that come or go above the viewport leave the index of the first row whose middle is in the bounds
    /// where it was, and a new row counts 52 points until it is measured (List memo, "Cells").
    func keepFirstVisibleIndex(_ rows: [ObjectIdentifier]) {
        guard rows != dataRowOrder, let first = dataRowOrder.firstIndex(where: {
            (dataRowFrames[$0]?.midY ?? 0) > contentOffset.y
        }), first < rows.count else { return }
        let above = { (ids: ArraySlice<ObjectIdentifier>) in
            ids.reduce(0) { $0 + (self.dataRowFrames[$1]?.height ?? 52) }
        }
        let change = above(rows.prefix(first)) - above(dataRowOrder.prefix(first))
        guard change != 0 else { return }
        contentOffset.y += change
        updateIndicator(for: contentOffset)
    }

    /// S31: a list's indicator takes a new frame when its track changes or its content stops overflowing,
    /// besides when the offset changes. A change of content that fits leaves it.
    /// A turn has already `taken` its frame, from the content as it stood then.
    func reviseIndicator(taken: Bool = false) {
        let now = (top: insets.top + indicatorMargins.top - collapsibleTitle, bottom: indicatorBottomExclusion,
                   clearance: usesScreenIndicatorClearance ? screenTopClearance : 0,
                   height: bounds.height, overflows: contentOverflows)
        let last = indicatorLayout
        indicatorLayout = now
        if !taken, let last, last.top != now.top || last.bottom != now.bottom || last.clearance != now.clearance
            || last.height != now.height
            || last.overflows && !now.overflows {
            updateIndicator(for: contentOffset)
        }
    }

    /// S31: a touch in the part of the list that nothing insets gives fitting content's indicator its length.
    func touched(at point: CGPoint) {
        guard !contentOverflows,
              bounds.inset(by: insets).contains(convert(point, from: window)) else { return }
        updateIndicator(for: contentOffset)
        engine?.invalidate()
    }

    func updateIndicator(for offset: CGPoint, contentHeight: CGFloat? = nil) {
        let adjusted = adjustedContentInset
        let total = (contentHeight ?? contentSize.height) + adjusted.top + insets.bottom
        let top = indicatorTopExclusion
        let x = bounds.width - 6 - indicatorMargins.right - verticalIndicatorInsets.right
        let track = max(0, bounds.height - top - indicatorBottomExclusion - 6)
        let overflow = total - bounds.height
        let scale = UIScreen.main.scale
        guard overflow > 0 else {
            // S29: fitting content has its share of the track; before the first layout the list has none.
            guard indicatorLayout != nil else { indicatorFrame = nil; return }
            let fitted = insets.top + indicatorMargins.top + verticalIndicatorInsets.top - collapsibleTitle
            let length = max(7, total - fitted - indicatorBottomExclusion - 6)
            indicatorFrame = CGRect(x: x,
                y: bounds.height - indicatorBottomExclusion - 3 - length, width: 3, height: length)
            return
        }
        let length = max(36, (track * bounds.height / total * scale).rounded() / scale)
        let progress = min(1, max(0, (offset.y + adjusted.top) / overflow))
        let position = ((top + 3 + (track - length) * progress) * scale).rounded() / scale
        indicatorFrame = CGRect(x: x, y: position, width: 3, height: length)
    }

    override func layoutSubviews() {
        // The list supplies its own row and indicator layout.
    }
}

// Material drawing is pending. Preserve the resting list edge-effect view geometry.
@MainActor private func addNavigationMaterial(to parent: UIView, height: CGFloat, atBottom: Bool, includesImage: Bool, top: CGFloat? = nil,
                                              sides: (left: CGFloat, width: CGFloat)? = nil, alpha: CGFloat = 0) {
    let region = ListDecoration(frame: CGRect(x: sides?.left ?? 0, y: top ?? (atBottom ? parent.bounds.height - height : 0),
                                               width: sides?.width ?? parent.bounds.width, height: height))
    region.alpha = alpha
    region.isUserInteractionEnabled = false
    parent.addSubview(region)
    region.addSubview(UIView(frame: region.bounds))
    let overlay = UIView(frame: region.bounds)
    overlay.alpha = 0
    overlay.backgroundColor = .black
    region.addSubview(overlay)
    // The lower image starts 4.8 points into its region and is centred on the region's end.
    let imageHeight: CGFloat = atBottom ? 2 * (height - 4.8) : 332
    let imageCenter = atBottom ? height : 0
    let imageFrame = CGRect(x: -120, y: imageCenter - imageHeight / 2,
                            width: region.bounds.width + 240, height: imageHeight)
    let image = UIImageView(frame: includesImage ? imageFrame : .zero)
    image.alpha = includesImage ? 0.01 : 0
    image.isHidden = !includesImage
    region.addSubview(image)
}

// The top edge of a pushed inline scroll view carries the navigation material behind the bar.
@MainActor internal func addInlineNavigationEdgeEffect(to scroll: UIScrollView) {
    let material = ListDecoration(frame: scroll.bounds)
    material.isUserInteractionEnabled = false
    scroll.addSubview(material)
    addNavigationMaterial(to: material, height: 170.8, atBottom: false, includesImage: true)
}

// The tab bar's bottom edge effect extends past the viewport where it meets the window's side safe areas.
@MainActor internal func addTabBarEdgeEffect(to scroll: UIScrollView, viewport: CGRect, barTop: CGFloat) {
    guard let window = scroll.window, viewport.maxY > barTop else { return }
    let top = barTop - 64.8
    let reach = backgroundReach(viewport, host: window.bounds, safe: window.safeAreaInsets)
    let region = CGRect(x: reach.minX, y: top, width: reach.width, height: window.bounds.maxY - top)
    let local = scroll.convert(region, from: window)
    let material = ListDecoration(frame: scroll.bounds)
    material.isUserInteractionEnabled = false
    // The start replay retains the effect's views when the list ends above the effect.
    material.alpha = scroll.contentSize.height > local.minY ? 1 : 0
    scroll.addSubview(material)
    addNavigationMaterial(to: material, height: region.height, atBottom: true, includesImage: true,
                          top: local.minY - scroll.bounds.minY,
                          sides: (local.minX - scroll.bounds.minX, region.width), alpha: 1)
}

@MainActor internal final class ListDeferredRow {
    let node: ViewNode
    let build: () -> ViewLayout

    init(node: ViewNode, build: @escaping () -> ViewLayout) {
        self.node = node
        self.build = build
    }
}

// The corner of a section card as a rule of its row's size: three cubic curves, fitted to the recorded corners
// (List memo, "The section card's corners").
internal enum SectionCardCorner {
    static let radius: CGFloat = 26
    // From the side edge to the top edge of a row tall enough for the whole curve: (in from the side, down from the top),
    // in radii.
    static let points: [(CGFloat, CGFloat)] = [
        (0, 1.540898), (0, 1.524044), (0, 0.873396), (0.048427, 0.748849), (0.105646, 0.408097),
        (0.408097, 0.105646), (0.748849, 0.048427), (0.873396, 0), (1.524044, 0), (1.540898, 0),
    ]
    // How far each of the first seven moves for each point by which half the row is shorter than the curve.
    static let shortening: [(CGFloat, CGFloat)] = [
        (-0.3563, 2.6327), (0.1539, 0.2671), (-0.1124, 0.5161), (-0.0481, 0.0693),
        (0.0219, -0.0487), (0.0318, -0.0069), (0.001, -0.0001),
    ]

    // The corner of a row of this size, from its top edge to its side.
    static func curve(_ size: CGSize) -> [CGPoint] {
        let short = max(0, points[0].1 * radius - size.height / 2)
        let controls = points.enumerated().map { index, point in
            let move = index < shortening.count ? shortening[index] : (0, 0)
            return CGPoint(x: point.0 * radius + move.0 * short, y: point.1 * radius + move.1 * short)
        }
        var result: [CGPoint] = []
        for first in [0, 3, 6] {
            for step in 0...32 {
                let t = CGFloat(step) / 32, u = 1 - t
                let weights = [u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t]
                let point = weights.enumerated().reduce(CGPoint.zero) { sum, weight in
                    CGPoint(x: sum.x + weight.element * controls[first + weight.offset].x,
                            y: sum.y + weight.element * controls[first + weight.offset].y)
                }
                // Each end of a side keeps to its half of the row.
                result.append(CGPoint(x: min(max(0, point.x), size.width / 2), y: min(max(0, point.y), size.height / 2)))
            }
        }
        return result.reversed()
    }

    // The outline of `rect` with the given corners rounded and the others square.
    static func outline(_ rect: CGRect, corners: UIRectCorner) -> CGPath {
        let path = CGMutablePath()
        let rounded = corners.isEmpty ? [] : curve(rect.size)
        // In drawing order, with whether the outline reaches the corner along its top or bottom edge.
        let order: [(corner: UIRectCorner, right: Bool, bottom: Bool, alongEdgeFirst: Bool)] = [
            (.topLeft, false, false, false), (.topRight, true, false, true),
            (.bottomRight, true, true, false), (.bottomLeft, false, true, true)]
        for entry in order {
            let points = corners.contains(entry.corner) ? rounded : [.zero]
            for inward in entry.alongEdgeFirst ? points : points.reversed() {
                let point = CGPoint(x: entry.right ? rect.maxX - inward.x : rect.minX + inward.x,
                                    y: entry.bottom ? rect.maxY - inward.y : rect.minY + inward.y)
                if path.isEmpty { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
        path.closeSubpath()
        return path
    }
}

@MainActor internal struct ListCell {
    let layout: ViewLayout
    let frame: CGRect
    let content: CGRect
    // The corners of its section's card that this row holds.
    var corners: UIRectCorner = []
    // The backing of a removed row: it stays in the tree and paints nothing.
    var retired = false
}

/// The tint set on a list as a whole, which colors its rows' label icons; one set inside the list does
/// not (SwiftUI/Tint, "A row's icon").
internal enum ListTintKey: EnvironmentKey {
    static let defaultValue: Color? = nil
}

internal nonisolated struct ListLayoutView<Content: View>: View, LayoutView {
    let content: Content
    var isForm = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if environment[RefreshHandlerKey.self] != nil { engine.navigationScreen?.refreshesList = true }
        if node.listScroll?.hasLaidOut != true { engine.navigationScreen?.hasUnrealizedList = true }
        let updatePosition = engine.updatePosition
        let prior = engine.isBuildingList
        let discovering = engine.isDiscoveringListRows
        engine.isBuildingList = true
        engine.isDiscoveringListRows = true
        // The margins are the list's own; a scroll view in a row has none of them.
        var rows = environment
        rows.listContentMargins = [:]
        rows[FormRowKey.self] = isForm
        rows[ListTintKey.self] = environment.tint
        // The rows are no members of a stack around the list, which would otherwise build them all at once.
        let content = stackAxis.$value.withValue(nil) {
            engine.build(content, node: node.child(0), environment: rows, revision: revision)
        }
        engine.isDiscoveringListRows = discovering
        engine.isBuildingList = prior
        engine.appendListUpdates(engine.takeUpdates(from: updatePosition))
        let appearance = environment[ListAppearanceKey.self]
        return ViewLayout(count: 1, isScrollingList: true, sizing: { offer in
            CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
        }, draw: { rect, _ in
            guard let host = engine.host, !HiddenLayout.active else { return [:] }
            var safe = engine.addedArea?.container ?? engine.navigationRegion?.insets ?? host.safeAreaInsets
            let area = engine.safeArea(of: host)
            if area.keyboard > area.container.bottom { safe.bottom = area.insets(endingAt: rect.maxY).bottom }
            let bounds = area.frame
            let top = rect.minY <= bounds.minY + safe.top ? safe.top : 0
            let bottom = rect.maxY >= bounds.maxY - safe.bottom ? safe.bottom : 0
            let sides = engine.sideSafeArea(of: rect, host: host)
            let viewport = CGRect(x: rect.minX - sides.left, y: rect.minY - top,
                                  width: rect.width + sides.left + sides.right, height: rect.height + top + bottom)
            // Device safe-area bands can show rows. Only clip out space occupied by other content.
            let keyboard = engine.keyboardOverlap(viewport)
            var rowTapBounds = CGRect(x: viewport.minX, y: viewport.minY,
                                      width: viewport.width, height: viewport.height - keyboard)
            if engine.addedArea != nil {
                let left = area.added.left > 0 ? max(viewport.minX, bounds.minX + area.container.left) : viewport.minX
                let right = area.added.right > 0 ? min(viewport.maxX, bounds.maxX - area.container.right) : viewport.maxX
                let top = area.added.top > 0 ? max(viewport.minY, bounds.minY + area.container.top) : viewport.minY
                let bottom = area.added.bottom > 0 ? min(viewport.maxY, bounds.maxY - area.container.bottom) : viewport.maxY
                let insetBounds = CGRect(x: left, y: top, width: max(0, right - left), height: max(0, bottom - top))
                rowTapBounds = rowTapBounds.intersection(insetBounds)
            }
            let scroll = node.listScroll as? ListEditingScrollContainer ?? ListEditingScrollContainer.forList()
            node.listScroll = scroll
            scroll.engine = engine
            scroll.refreshAction = environment[RefreshHandlerKey.self]
            scroll.updating = true
            defer { scroll.updating = false }
            let destination = engine.navigationRegion == nil && engine.viewUnderEffect == nil ? host : engine.drawingView ?? host
            let wrapper = ListDecoration(frame: destination.convert(viewport, from: host.window))
            if engine.tabInsets != nil { applyTint(environment.tintColor, to: wrapper) }
            destination.addSubview(wrapper)
            engine.listContainers.append(wrapper)
            wrapper.addSubview(scroll)
            engine.accessibility.container(in: viewport)
            let oldWidth = scroll.bounds.width
            let oldViewportEnd = scroll.bounds.maxY
            scroll.frame = wrapper.bounds
            scrollingList(scroll, engine: engine, environment: environment)
            let presentsSearch = engine.navigationScreen?.search?.session.active == true
            // A list at its top stays there when the top inset moves, as on presenting search or turning the screen.
            let followsTop = scroll.hasLaidOut && scroll.insets.top != top && scroll.contentOffset.y == -scroll.insets.top
            scroll.presentsSearch = presentsSearch
            let previousTop = scroll.insets.top
            scroll.insets = UIEdgeInsets(top: top, left: 0, bottom: bottom, right: 0)
            scroll.sideInsets = sides
            scroll.screenTopClearance = scrollIndicatorTopClearance(for: viewport, in: host.window)
            // Before the offset is held to the content, it moves with the inset.
            if scroll.hasLaidOut { scroll.takeUpInsets() }
            if followsTop { scroll.contentOffset = CGPoint(x: 0, y: -top) }
            if engine.navigationScreen?.defersSearchRowPresentation == true && !scroll.hasLaidOut {
                engine.requestLayout(of: "List", because: "its rows wait for the search field")
                return [:]
            }
            scroll.usesScreenIndicatorClearance = viewport.maxX >= bounds.maxX && engine.navigationScreen?.search == nil
            let compact = host.traitCollection.verticalSizeClass == .compact
            let turnedToCompact = scroll.hasLaidOut && compact && !scroll.lastLayoutWasCompact
            if scroll.scrollRevision != scroll.renderedScrollRevision || !compact {
                scroll.rowsRetainedDuringTurn.removeAll()
            } else if turnedToCompact {
                scroll.rowsRetainedDuringTurn = scroll.visibleRowIDs
            }
            scroll.lastLayoutWasCompact = compact
            scroll.turned(compact: compact)
            scroll.carriesTitle = engine.navigationRegion?.title != nil
            let overscroll = scroll.keptOverscroll
            if scroll.hasLaidOut {
                let maximum = max(-top, scroll.contentSize.height - viewport.height + bottom)
                // Setting the content size moves the offset by the change of the inset, so an offset
                // within the old one stays.
                let minimum = -max(top, previousTop)
                scroll.contentOffset = CGPoint(x: 0, y: min(maximum, max(minimum, scroll.contentOffset.y)))
            }

            let scale = UIScreen.main.scale
            func ceilPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
            func alignPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
            let style = ListPaint(environment, appearance: appearance, width: viewport.width, sides: sides)
            scroll.indicatorMargins = style.margins.indicators
            let sections = listSections(content.rows)
            let dataRows = sections.flatMap(\.rows)
            if let mount = engine.navigationMount {
                // The first rows of a list that was empty under a presented field compact its image.
                if dataRows.isEmpty {
                    let underField = engine.navigationScreen?.search != nil && mount.searchView.superview != nil
                    scroll.emptyUnderField = underField ? mount.presentation : nil
                } else {
                    if !scroll.hasHadRows && scroll.emptyUnderField == mount.presentation
                        && mount.presentsRootScreen && engine.navigationRegion?.hasLargeTitle == true {
                        mount.searchView.capsule.useCompactMagnifier()
                    }
                    scroll.hasHadRows = true
                }
            }
            let dataRowOrder = dataRows.compactMap(\.rowIdentity)
            scroll.keepFirstVisibleIndex(dataRowOrder)
            let turned = scroll.hasLaidOut && oldWidth != viewport.width
            // A top accessory can obscure more of the old viewport than the new bottom band reserves.
            // Include that uncovered part in the measurement band, without retaining its backings.
            let uncovered = max(0, area.added.top - bottom)
            let placed = scroll.place(sections, style: style, engine: engine, viewport: viewport.size, top: top,
                                      remeasureRows: turned, previousViewportEnd: turnedToCompact ? oldViewportEnd : nil,
                                      additionalPrefetch: uncovered)
            var rows = placed.rows
            scroll.dataRowOrder = dataRowOrder
            scroll.dataRowFrames = placed.dataFrames
            for actions in placed.deferredUpdates.reversed() { engine.appendListUpdates(actions) }
            let height = placed.height
            // A widening under both bars takes the new measurement after the title goes inline
            // (List memo, the landscape probe and the app's Form). Other widenings keep the old measurement.
            if turned {
                let widening = viewport.width > oldWidth
                let underBothBars = scroll.carriesTitle && (engine.tabInsets?.bottom ?? 0) > host.safeAreaInsets.bottom
                let indicatorHeight: CGFloat
                if widening {
                    indicatorHeight = underBothBars ? height : scroll.contentSize.height
                } else {
                    indicatorHeight = placed.dataFrames.values.reduce(height) { $0 - ($1.height - 52) }
                }
                scroll.updateIndicator(for: scroll.contentOffset, contentHeight: indicatorHeight)
            }
            let shrankToFit = scroll.titleCollapsed && !turned && height < scroll.contentSize.height
                && height + top + bottom <= viewport.height
            scroll.contentSize = CGSize(width: viewport.width, height: height)
            if !scroll.hasLaidOut {
                scroll.installedUnderExpandedTitle = engine.navigationRegion?.replacesNonScrollingTitle == true
                scroll.contentOffset = CGPoint(x: 0, y: -top)
                scroll.hasLaidOut = true
            }
            // A new content size clamps in UIScrollView.
            if let overscroll { scroll.contentOffset.y = overscroll }
            // A collapsed inset clamps to the inline title's top. Once the rows shrink
            // enough to fit, return to the expanded title's top.
            if shrankToFit { scroll.contentOffset.y = -top }
            scroll.settleTitle()
            if let region = engine.navigationRegion {
                let collapsedBounds = scroll.carriesTitle && scroll.titleCollapsed ? region.collapsedRowInteractionBounds : nil
                if let interactionBounds = collapsedBounds ?? region.rowInteractionBounds {
                    rowTapBounds = rowTapBounds.intersection(interactionBounds)
                }
            }
            scroll.backgroundColor = style.hidesFill ? nil : sections.isEmpty ? environment.resolved(.systemBackground) : style.fill
            // The background goes on under the sides' insets without moving the list's views.
            // It is a layer: a tab's or a pushed screen's region ends before the screen does.
            let reach = backgroundReach(viewport, host: host.convert(host.bounds, to: host.window),
                                        safe: engine.detachedSheetInsets ?? host.safeAreaInsets)
            if reach != viewport {
                let ground = CALayer()
                ground.frame = reach.offsetBy(dx: -viewport.minX, dy: -viewport.minY)
                ground.backgroundColor = scroll.backgroundColor?.cgColor
                wrapper.layer.insertSublayer(ground, at: 0)
            }
            for child in scroll.subviews { child.removeFromSuperview() }
            @MainActor func decoration(_ frame: CGRect, on parent: UIView, color: UIColor? = nil) -> UIView {
                let view = ListDecoration(frame: frame)
                view.backgroundColor = color
                parent.addSubview(view)
                return view
            }
            for frame in style.sectionFills(placed.starts, height: height, viewport: viewport.size) {
                _ = decoration(frame, on: scroll, color: style.fill)
            }
            var preferences: Preferences = [:]
            var identifiedPreferences: [ObjectIdentifier: Preferences] = [:]
            var currentOrder: [ObjectIdentifier] = []
            let visible = CGRect(origin: scroll.contentOffset, size: viewport.size)
            let drawnHeaders = placed.headers.compactMap { cell -> CGRect? in
                guard cell.layout.count > 0, cell.layout.deferredRow == nil, cell.frame.intersects(visible) else { return nil }
                return cell.frame.offsetBy(dx: viewport.minX - visible.minX, dy: viewport.minY - visible.minY)
            }
            var textLeadingForSeparator: [CGFloat: CGFloat] = [:]
            var carried: UIView?
            @MainActor func render(_ cell: ListCell, header: Bool) {
                let container: UIView = header ? ListDecoration(frame: cell.frame) : ListRowCell(frame: cell.frame)
                scroll.addSubview(container)
                // A removed row keeps its cell, hidden (search_transition_binding_update).
                container.isHidden = cell.retired
                let traits = cell.layout.listTraits
                if style.clipsCards && !header && cell.frame.intersects(visible) {
                    // A card cuts what its rows draw, at its sides and its rounded ends (List memo).
                    // A row out of sight draws no content and needs no clip.
                    nashiSetLayerClipPath(container.layer, SectionCardCorner.outline(container.bounds, corners: cell.corners))
                }
                var backingView: UIView?
                if !header {
                    let backing = decoration(container.bounds, on: container)
                    backingView = backing
                    style.fill(backing, behind: traits)
                }
                let body = decoration(container.bounds, on: container)
                let drawing = decoration(body.bounds, on: body)
                // A row moves after it is drawn, so that what is drawn goes with it.
                defer { if !header { carried = scroll.carry(cell.layout, container, parts: [backingView, body]) ?? carried } }
                guard cell.layout.count > 0, cell.frame.intersects(visible), cell.layout.deferredRow == nil else {
                    guard !header, !cell.retired else { return }
                    let kept = cell.layout.rowIdentity.flatMap { scroll.rowViews[$0] }
                    let holdsControls = kept?.views.isEmpty == false
                    // A cell out of the list's bounds or whose row was not laid out this time is hidden, and so is
                    // one that keeps controls it does not draw (List memo, "Cells"). The cell of the field with the focus stays shown
                    // (controls_focus_and_state_across_scroll).
                    let retainedDuringTurn = cell.layout.rowIdentity.map { scroll.rowsRetainedDuringTurn.contains($0) } ?? false
                    if holdsControls || (!retainedDuringTurn && (cell.layout.deferredRow != nil || !cell.frame.intersects(visible))) {
                        container.isHidden = kept?.text.fields.contains(where: \.isFirstResponder) != true
                    }
                    if let kept, holdsControls {
                        for view in kept.views { drawing.addSubview(view) }
                        engine.textEntry.keep(kept.text)
                    }
                    return
                }
                merge(&preferences, scroll.drawBackground(traits, engine: engine, in: backingView,
                    frame: cell.frame.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y)))
                let previousDrawingView = engine.drawingView
                let previousTextRecorder = engine.recordRowTextFrame
                let previousScrolled = engine.drawsScrolledContent
                engine.drawingView = drawing
                engine.drawsScrolledContent = true
                var firstText: CGRect?
                engine.recordRowTextFrame = header ? nil : { frame in
                    if firstText == nil { firstText = frame }
                }
                defer {
                    engine.drawingView = previousDrawingView
                    engine.recordRowTextFrame = previousTextRecorder
                    engine.drawsScrolledContent = previousScrolled
                }
                let global = cell.content.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y)
                let outerCard = engine.rowCard
                engine.rowCard = style.clipsCards && !header
                    ? cell.frame.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y)
                    : nil
                defer { engine.rowCard = outerCard }
                let fieldStart = engine.textEntry.drawnCount, focusStart = engine.textEntry.registrations.count
                let firstRegion = engine.tapRegions.count
                let values = engine.accessibility.row(drawing, isHeader: header) { cell.layout.render(in: global) }
                // FormControls memo, "A button's row".
                if !header && cell.layout.fillsListRow && engine.tapRegions.count == firstRegion + 1 {
                    let region = engine.tapRegions.removeLast()
                    let row = cell.frame.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y)
                    let hitRect = row.intersection(rowTapBounds)
                    // Section headers draw above rows and span the same card width.
                    var exposed = hitRect.isEmpty ? [] : [hitRect]
                    for headerFrame in drawnHeaders {
                        exposed = exposed.flatMap { rect -> [CGRect] in
                            let covered = rect.intersection(headerFrame)
                            guard !covered.isEmpty else { return [rect] }
                            let above = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: covered.minY - rect.minY)
                            let below = CGRect(x: rect.minX, y: covered.maxY, width: rect.width, height: rect.maxY - covered.maxY)
                            return [above, below].filter { !$0.isEmpty }
                        }
                    }
                    for rect in exposed {
                        engine.tapRegions.append(.init(node: region.node, rect: rect, count: region.count,
                                                       action: region.action, press: region.press))
                    }
                }
                if !header, let id = cell.layout.rowIdentity {
                    scroll.rowViews[id] = (drawing.subviews, engine.textEntry.part(from: fieldStart, registrations: focusStart))
                }
                if let firstText {
                    let edge = style.rightToLeft ? firstText.maxX : firstText.minX
                    textLeadingForSeparator[alignPixel(cell.frame.maxY) - 1] = edge - viewport.minX + scroll.contentOffset.x
                }
                if let identity = cell.layout.rowIdentity {
                    currentOrder.append(identity)
                    identifiedPreferences[identity] = values
                } else {
                    merge(&preferences, values)
                }
            }
            let activeIDs = Set(rows.compactMap { $0.layout.rowIdentity })
            let dataIDs = Set(scroll.dataRowOrder)
            let removed = scroll.mountedRowOrder.filter { !dataIDs.contains($0) && !activeIDs.contains($0) }
            let newBackings = activeIDs.subtracting(scroll.mountedRowOrder).count
            for id in removed.prefix(newBackings) { scroll.backingFrames.removeValue(forKey: id) }
            for id in removed.dropFirst(newBackings) {
                if let frame = scroll.backingFrames[id] {
                    rows.append(ListCell(layout: ViewLayout(rowIdentity: id), frame: frame, content: .zero, retired: true))
                }
            }
            for row in rows {
                if let id = row.layout.rowIdentity { scroll.backingFrames[id] = row.frame }
            }
            let ids = rows.compactMap { $0.layout.rowIdentity }
            let idSet = Set(ids)
            let visibleIDs = Set(rows.filter { $0.layout.count > 0 && $0.layout.deferredRow == nil && $0.frame.intersects(visible) }.compactMap { $0.layout.rowIdentity })
            let newlyVisible = visibleIDs.subtracting(scroll.visibleRowIDs)
            let scrolled = scroll.scrollRevision != scroll.renderedScrollRevision
            let reattaching = scrolled && scroll.visibleRowIDs.isDisjoint(with: visibleIDs)
            let retained = scroll.mountedRowOrder.filter { idSet.contains($0) && !(reattaching && newlyVisible.contains($0)) }
            let retainedSet = Set(retained)
            let rowOrder = retained + ids.filter { !retainedSet.contains($0) }
            scroll.mountedRowOrder = rowOrder
            scroll.visibleRowIDs = visibleIDs
            scroll.renderedScrollRevision = scroll.scrollRevision
            let order = Dictionary(rowOrder.enumerated().map { ($0.element, $0.offset) }, uniquingKeysWith: { first, _ in first })
            let orderedRows = rows.sorted { lhs, rhs in
                let left = lhs.layout.rowIdentity.flatMap { order[$0] } ?? Int.max
                let right = rhs.layout.rowIdentity.flatMap { order[$0] } ?? Int.max
                return left < right
            }
            scroll.rowViews = scroll.rowViews.filter { idSet.contains($0.key) }
            for row in orderedRows { render(row, header: false) }
            for line in style.lines(placed.lines, in: visible, textEdges: textLeadingForSeparator, environment: environment) {
                _ = decoration(line.rect, on: scroll, color: line.color)
            }
            for footer in placed.footers { render(footer, header: true) }
            for header in placed.headers { render(header, header: true) }
            if let carried { scroll.bringSubviewToFront(carried) }
            if let region = engine.navigationRegion, region.hasLargeTitle, let title = region.title {
                // The expanded title scrolls with the list, while the inline title remains in the bar.
                let width = viewport.width - sides.left - sides.right
                let height = ListScrollContainer.scrollingTitleHeight
                let titleBlock = ListDecoration(frame: CGRect(x: sides.left, y: -height, width: width, height: height))
                fillScrollingTitle(titleBlock, title: title, width: width, pushed: region.isPushed)
                titleBlock.alpha = scroll.titleCollapsed ? 0 : 1
                scroll.addSubview(titleBlock)
                if scroll.contentOffset.y > -top, !HiddenLayout.active, let ground = scroll.backgroundColor {
                    engine.navigationMount?.scrolledContent = (scroll.titleCollapsed, ground)
                }
            }
            let previous = scroll.preferenceOrder.filter { identifiedPreferences[$0] != nil }
            scroll.preferenceOrder = previous + currentOrder.filter { !previous.contains($0) }
            var ordered: Preferences = [:]
            for id in scroll.preferenceOrder {
                if let value = identifiedPreferences[id] { merge(&ordered, value) }
            }
            merge(&ordered, preferences)
            preferences = ordered
            if let region = engine.navigationRegion, engine.navigationMount?.bar.superview != nil || presentsSearch {
                let material = ListDecoration(frame: scroll.bounds)
                material.isUserInteractionEnabled = false
                scroll.addSubview(material)
                let scrollable = scroll.contentSize.height + top + bottom > viewport.height
                // On the stack's first screen a toolbar item shows the upper image of a short list;
                // elsewhere a list that replaced the screen's content shows it.
                let isFirstScreen = engine.navigationMount.map { $0.presentsRootScreen && $0.presentation == 1 } ?? false
                let shortListImage = region.title != nil && (isFirstScreen
                    ? engine.navigationScreen?.hasToolbarItem == true
                    : scroll.installedUnderExpandedTitle)
                if !presentsSearch {
                    addNavigationMaterial(to: material, height: 170.8, atBottom: false, includesImage: scrollable || shortListImage)
                }
                if engine.navigationScreen?.search != nil {
                    // The region starts 64.8 points above the field's capsule. At rest it ends with
                    // the screen; under a presented field it ends 64.8 points below the keyboard's top.
                    let top = viewport.height - region.insets.bottom - 54.8
                    let height = presentsSearch ? NavigationSearchView.presentedSpan + 2 * 64.8 : region.insets.bottom + 54.8
                    addNavigationMaterial(to: material, height: height, atBottom: true, includesImage: true, top: top)
                }
            }
            if scroll.refreshAction != nil {
                let presentation = scroll.refreshPresentation
                scroll.refreshControl = presentation.control
                if presentation.control.superview !== presentation.view {
                    presentation.view.addSubview(presentation.control)
                }
                if let bar = engine.navigationMount?.bar {
                    presentation.layout(width: bar.bounds.width, y: 54)
                    bar.installRefreshControl(presentation.view)
                } else {
                    presentation.layout(width: viewport.width, y: scroll.contentOffset.y + top - 60)
                    scroll.addSubview(presentation.view)
                }
            } else if scroll.refreshControl != nil {
                scroll.refreshPresentation.view.removeFromSuperview()
                scroll.refreshControl = nil
            }
            if let barTop = engine.tabBarTop {
                addTabBarEdgeEffect(to: scroll, viewport: viewport, barTop: barTop)
            }
            scroll.collapsibleTitle = !presentsSearch && engine.navigationRegion?.hasLargeTitle == true ? 52 : 0
            scroll.reviseIndicator(taken: turned)
            // A searchable large-title list has a collapsible 52-point title track.
            // The resting indicator has the track's length less its two 3-point margins.
            let titleTrack: CGFloat = engine.navigationScreen?.search != nil && engine.navigationRegion?.hasLargeTitle == true ? 52 : 0
            let initialLength = max(7, titleTrack - 6)
            // Before any scroll, a list that starts below the screen's top stands clear of the safe area alone
            // (SwiftUI/FormParts/indicator_rest_*). A scrolled track keeps the screen's clearance there too.
            let exclusion = viewport.minY <= 0 ? scroll.indicatorBottomExclusion
                : scroll.insets.bottom + scroll.indicatorMargins.bottom + scroll.verticalScrollIndicatorInsets.bottom
            let initialIndicator = CGRect(x: viewport.width - sides.right - 6 - scroll.verticalScrollIndicatorInsets.right,
                y: viewport.height - exclusion - 3 - initialLength, width: 3, height: initialLength)
            let indicatorFrame = (scroll.indicatorFrame ?? initialIndicator).offsetBy(dx: 0, dy: scroll.contentOffset.y)
            let indicator = decoration(indicatorFrame, on: scroll)
            indicator.alpha = 0
            let thumb = UIView(frame: indicator.bounds)
            thumb.backgroundColor = environment.colorScheme == .dark ? UIColor(white: 1, alpha: 0.5) : UIColor(red: 0, green: 0, blue: 0, alpha: 0.35)
            thumb.layer.cornerRadius = 1.5
            indicator.addSubview(thumb)
            return preferences
        })
    }
}
