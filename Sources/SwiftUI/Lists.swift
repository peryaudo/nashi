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
extension NavigationLink: SingleListRow {}
extension Text: SingleListRow {}
extension Rectangle: SingleListRow {}
extension Image: SingleListRow {}
extension Label: SingleListRow {}
extension Spacer: SingleListRow {}
extension Divider: SingleListRow {}
extension HStack: SingleListRow {}
extension VStack: SingleListRow {}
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
extension ChangeView: ListRowWrapper { typealias WrappedRow = Content }
extension ReceiveView: ListRowWrapper { typealias WrappedRow = Content }
extension TapLayoutView: ListRowWrapper { typealias WrappedRow = Content }
extension BlurLayoutView: ListRowWrapper { typealias WrappedRow = Content }
extension ListTraitView: ListRowWrapper { typealias WrappedRow = Content }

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

@MainActor internal final class ListScrollContainer: UIScrollView {
    var refreshAction: (@Sendable () async -> Void)?
    lazy var refreshPresentation = RefreshIndicatorPresentation()
    var insets = UIEdgeInsets.zero
    weak var engine: ViewEngine?
    var hasLaidOut = false
    var installedUnderExpandedTitle = false
    var updating = false
    var indicatorFrame: CGRect?
    var usesScreenIndicatorClearance = false
    /// The part of the top inset that is a large title, which the indicator's track does not leave free.
    var collapsibleTitle: CGFloat = 0
    private var indicatorLayout: (top: CGFloat, bottom: CGFloat, height: CGFloat, overflows: Bool)?
    let editor = ListRowEditor()
    var indicatorMargins = UIEdgeInsets.zero
    var preferenceOrder: [ObjectIdentifier] = []
    var mountedRowOrder: [ObjectIdentifier] = []
    var backingFrames: [ObjectIdentifier: CGRect] = [:]
    var dataRowOrder: [ObjectIdentifier] = []
    var dataRowFrames: [ObjectIdentifier: CGRect] = [:]
    var visibleRowIDs: Set<ObjectIdentifier> = []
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

    /// After a layout the title follows the offset the list was left at, which its own clamps may have moved.
    func settleTitle() {
        if carriesTitle { titleCollapsed = bounds.origin.y + insets.top >= 52 }
    }

    override var adjustedContentInset: UIEdgeInsets { insets }
    // S31: the recorded lists have no content inset, so their safe area is the adjusted inset.
    override var safeAreaInsets: UIEdgeInsets { insets }

    override var contentOffset: CGPoint {
        get { bounds.origin }
        set {
            precondition(newValue.x.isFinite && newValue.y.isFinite)
            let scale = UIScreen.main.scale
            var offset = CGPoint(x: (newValue.x * scale).rounded() / scale, y: (newValue.y * scale).rounded() / scale)
            guard offset != bounds.origin else { return }
            if !updating && carriesTitle {
                // The title's 52 points collapse or return, and the offset moves by as much.
                let collapses = offset.y + insets.top >= 52
                if collapses != titleCollapsed { offset.y += collapses ? 52 : -52 }
                titleCollapsed = collapses
                placedTop = insets.top
            }
            bounds.origin = offset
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
        return insets.bottom > 0 && usesScreenIndicatorClearance ? max(inset, 62) : inset
    }

    private var contentOverflows: Bool { contentSize.height + insets.top + insets.bottom > bounds.height }

    /// S31: a list's indicator takes a new frame when its track changes or its content stops overflowing,
    /// besides when the offset changes. A change of content that fits leaves it.
    func reviseIndicator() {
        let now = (top: insets.top + indicatorMargins.top - collapsibleTitle, bottom: indicatorBottomExclusion,
                   height: bounds.height, overflows: contentOverflows)
        let last = indicatorLayout
        indicatorLayout = now
        if let last, last.top != now.top || last.bottom != now.bottom || last.height != now.height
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

    func updateIndicator(for offset: CGPoint) {
        let total = contentSize.height + insets.top + insets.bottom
        let top = insets.top + indicatorMargins.top
        let x = bounds.width - 6 - indicatorMargins.right
        let track = max(0, bounds.height - top - indicatorBottomExclusion - 6)
        let overflow = total - bounds.height
        let scale = UIScreen.main.scale
        guard overflow > 0 else {
            // S29: fitting content has its share of the track; before the first layout the list has none.
            guard indicatorLayout != nil else { indicatorFrame = nil; return }
            let length = max(7, total - (top - collapsibleTitle) - indicatorBottomExclusion - 6)
            indicatorFrame = CGRect(x: x,
                y: bounds.height - indicatorBottomExclusion - 3 - length, width: 3, height: length)
            return
        }
        let length = max(36, (track * bounds.height / total * scale).rounded() / scale)
        let progress = min(1, max(0, (offset.y + insets.top) / overflow))
        let position = ((top + 3 + (track - length) * progress) * scale).rounded() / scale
        indicatorFrame = CGRect(x: x, y: position, width: 3, height: length)
    }

    override func layoutSubviews() {
        // The list supplies its own row and indicator layout.
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        editor.keeping(super.hitTest(point, with: event), at: point, list: self)
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first, editor.began(at: touch.location(in: self), time: touch.timestamp) { return }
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
}

// Material drawing is pending. Preserve the resting list edge-effect view geometry.
@MainActor private func addNavigationMaterial(to parent: UIView, height: CGFloat, atBottom: Bool, includesImage: Bool, top: CGFloat? = nil) {
    let region = ListDecoration(frame: CGRect(x: 0, y: top ?? (atBottom ? parent.bounds.height - height : 0),
                                               width: parent.bounds.width, height: height))
    region.alpha = 0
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
private enum SectionCardCorner {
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

@MainActor private struct ListCell {
    let layout: ViewLayout
    let frame: CGRect
    let content: CGRect
    // The corners of its section's card that this row holds.
    var corners: UIRectCorner = []
    // The backing of a removed row: it stays in the tree and paints nothing.
    var retired = false
}

internal nonisolated struct ListLayoutView<Content: View>: View, LayoutView {
    let content: Content
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if environment[RefreshHandlerKey.self] != nil { engine.navigationScreen?.refreshesList = true }
        if node.listScroll?.hasLaidOut != true { engine.navigationScreen?.hasUnrealizedList = true }
        let updatePosition = engine.updatePosition
        let prior = engine.isBuildingList
        let discovering = engine.isDiscoveringListRows
        engine.isBuildingList = true
        engine.isDiscoveringListRows = true
        let content = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        engine.isDiscoveringListRows = discovering
        engine.isBuildingList = prior
        engine.appendListUpdates(engine.takeUpdates(from: updatePosition))
        let appearance = environment[ListAppearanceKey.self]
        return ViewLayout(count: 1, isScrollingList: true, sizing: { offer in
            CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
        }, draw: { rect, _ in
            guard let host = engine.host, !HiddenLayout.active else { return [:] }
            var safe = engine.navigationRegion?.insets ?? host.safeAreaInsets
            let area = engine.safeArea(of: host)
            if area.keyboard > area.container.bottom { safe.bottom = area.insets(endingAt: rect.maxY).bottom }
            let bounds = area.frame
            let top = rect.minY <= bounds.minY + safe.top ? safe.top : 0
            let bottom = rect.maxY >= bounds.maxY - safe.bottom ? safe.bottom : 0
            let viewport = CGRect(x: rect.minX, y: rect.minY - top, width: rect.width, height: rect.height + top + bottom)
            let scroll = node.listScroll ?? ListScrollContainer(frame: .zero)
            node.listScroll = scroll
            scroll.engine = engine
            scroll.refreshAction = environment[RefreshHandlerKey.self]
            scroll.updating = true
            defer { scroll.updating = false }
            let destination = engine.navigationRegion == nil ? host : engine.drawingView ?? host
            let wrapper = ListDecoration(frame: destination.convert(viewport, from: host.window))
            destination.addSubview(wrapper)
            engine.listContainers.append(wrapper)
            wrapper.addSubview(scroll)
            engine.accessibility.container(in: viewport)
            scroll.frame = wrapper.bounds
            let presentsSearch = engine.navigationScreen?.search?.session.active == true
            // A list at its top stays there when presenting or ending search moves the top inset.
            let followsTop = scroll.hasLaidOut && scroll.presentsSearch != presentsSearch
                && scroll.contentOffset.y == -scroll.insets.top
            scroll.presentsSearch = presentsSearch
            scroll.insets = UIEdgeInsets(top: top, left: 0, bottom: bottom, right: 0)
            if followsTop { scroll.contentOffset = CGPoint(x: 0, y: -top) }
            if engine.navigationScreen?.defersSearchRowPresentation == true && !scroll.hasLaidOut {
                engine.invalidate()
                return [:]
            }
            scroll.usesScreenIndicatorClearance = viewport.maxX >= bounds.maxX && engine.navigationScreen?.search == nil
            scroll.carriesTitle = engine.navigationRegion?.title != nil
            let overscroll = scroll.keptOverscroll
            if scroll.hasLaidOut {
                let maximum = max(-top, scroll.contentSize.height - viewport.height + bottom)
                scroll.contentOffset = CGPoint(x: 0, y: min(maximum, max(-top, scroll.contentOffset.y)))
            }

            let scale = UIScreen.main.scale
            func ceilPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
            func alignPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
            @MainActor func contentSize(_ layout: ViewLayout, proposal: CGSize) -> CGSize {
                let offered = layout.size(proposal)
                let intrinsic = layout.size(CGSize(width: proposal.width, height: CGFloat.nan))
                return intrinsic.height > offered.height ? intrinsic : offered
            }
            let margins = ListMargins(environment, appearance: appearance)
            scroll.indicatorMargins = margins.indicators
            let cardWidth = max(0, viewport.width - margins.left - margins.right)
            let leading = margins.left + 16
            let plain = appearance == .plain
            let flat = plain || appearance == .inset
            let rtl = environment.layoutDirection == .rightToLeft
            let width = max(0, cardWidth - 32)
            let fill = environment.resolved(flat ? .systemBackground : .systemGroupedBackground)
            let hidesFill = environment.scrollContentBackgroundVisibility == .hidden
            let rowColor = environment.resolved(flat ? .systemBackground : .secondarySystemGroupedBackground)
            let separatorColor = environment.resolved(.separator)
            let separators = ListSeparators(appearance: appearance,
                                            square: appearance == .insetGrouped && margins.left == 0 && margins.right == 0,
                                            inner: leading...leading + width, card: margins.left...margins.left + cardWidth,
                                            width: viewport.width)
            var sections: [(header: ViewLayout?, rows: [ViewLayout], footer: ViewLayout?)] = []
            var pending: [ViewLayout] = []
            func flush() {
                if !pending.isEmpty { sections.append((nil, pending, nil)); pending = [] }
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
                            sections.append((header.count > 0 ? header : nil, sectionRows, footer))
                        }
                    case let .footer(layout):
                        flush()
                        sections.append((nil, [], layout))
                    }
                }
                flush()
            }
            collect(content.rows)
            // An unmeasured insertion above the viewport uses the minimum
            // estimate rather than the measured height at its leading visible row.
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
            let previousIDs = Set(scroll.dataRowOrder)
            let firstVisible = scroll.dataRowOrder.first {
                guard let frame = scroll.dataRowFrames[$0] else { return false }
                return frame.maxY > scroll.contentOffset.y
            }.flatMap { scroll.dataRowFrames[$0] }
            var estimateAdjustment: CGFloat = 0
            for (index, row) in dataRows.enumerated() {
                guard let id = row.rowIdentity, row.deferredRow != nil,
                      !previousIDs.contains(id), index < scroll.dataRowOrder.count,
                      let oldFrame = scroll.dataRowFrames[scroll.dataRowOrder[index]],
                      oldFrame.maxY <= scroll.contentOffset.y else { continue }
                estimateAdjustment += 52 - (firstVisible?.height ?? oldFrame.height)
            }
            if estimateAdjustment != 0 {
                scroll.contentOffset.y += estimateAdjustment
                scroll.updateIndicator(for: scroll.contentOffset)
            }
            var dataFrames: [ObjectIdentifier: CGRect] = [:]
            var rows: [ListCell] = []
            var headers: [ListCell] = []
            var footers: [ListCell] = []
            var lines: [ListLine] = []
            var starts: [CGFloat] = []
            var editable: [ListRowEditor.Row] = []
            let offset = scroll.hasLaidOut ? scroll.contentOffset.y : -top
            let viewportEnd = offset + viewport.height
            var deferredUpdates: [[() -> Void]] = []
            var y: CGFloat = margins.top ?? 0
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
                        deferredUpdates.append(engine.takeUpdates(from: position))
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
                deferredUpdates.append(engine.takeUpdates(from: position))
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
                starts.append(alignPixel(y))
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
                        next += ceilPixel(box.height(size.height))
                    }
                }
                var headerCell: ListCell?
                if let header = section.header { headerCell = placeBox(header, .header, always: flat) }
                var last: ListRowTraits?
                for (rowIndex, entry) in section.rows.enumerated() {
                    var row = entry
                    var box = ListBox(.row, entry.listTraits.insets, appearance: appearance)
                    var size: CGSize
                    if let deferred = entry.deferredRow {
                        let rowNode = deferred.node
                        let estimate = rowNode.listMeasuredSize ?? box.proposal(in: cardWidth)
                        let estimatedHeight = ceilPixel(box.height(estimate.height))
                        if early[rowIndex] != nil || y < viewportEnd && y + estimatedHeight > offset {
                            row = early[rowIndex] ?? realize(entry, deferred)
                            box = ListBox(.row, row.listTraits.insets, appearance: appearance)
                            size = contentSize(row, proposal: box.proposal(in: cardWidth))
                            rowNode.listMeasuredSize = size
                            rowNode.listRowVisible = true
                        } else {
                            if rowNode.listRowVisible { rowNode.leaveListViewport() }
                            rowNode.listRowVisible = false
                            if rowNode.listMeasuredSize == nil && y >= viewportEnd && y - headerGrowth < viewportEnd {
                                let prior = engine.isBuildingList
                                engine.isBuildingList = true
                                engine.isMeasuringListRow = true
                                size = contentSize(deferred.build(), proposal: box.proposal(in: cardWidth))
                                engine.isMeasuringListRow = false
                                engine.isBuildingList = prior
                                rowNode.listMeasuredSize = size
                                // The prefetched backing keeps its estimated geometry
                                // until it is laid out in the visible viewport.
                                let growth = scroll.hasLaidOut ? headerGrowth : sectionHeaderGrowth
                                rowNode.listMeasuredFrame = CGRect(x: margins.left, y: alignPixel(y - growth),
                                    width: cardWidth, height: estimatedHeight)
                            } else {
                                size = estimate
                            }
                        }
                    } else {
                        size = contentSize(row, proposal: box.proposal(in: cardWidth))
                    }
                    let height = ceilPixel(box.height(size.height))
                    let frame = CGRect(x: margins.left, y: alignPixel(y), width: cardWidth, height: height)
                    var corners: UIRectCorner = []
                    if rowIndex == 0 { corners.formUnion([.topLeft, .topRight]) }
                    if rowIndex == section.rows.count - 1 { corners.formUnion([.bottomLeft, .bottomRight]) }
                    if let id = entry.rowIdentity { dataFrames[id] = frame }
                    let traits = row.listTraits
                    if let id = entry.rowIdentity { editable.append(ListRowEditor.Row(id: id, frame: frame, traits: traits)) }
                    if row.deferredRow == nil {
                        entry.deferredRow?.node.listMeasuredFrame = frame
                        rows.append(ListCell(layout: row, frame: frame, content: box.content(size, in: frame, rightToLeft: rtl), corners: corners))
                    } else if let cached = row.deferredRow?.node.listMeasuredFrame {
                        rows.append(ListCell(layout: row, frame: cached, content: .zero, corners: corners))
                    }
                    if let line = last.map({ separators.between($0, traits, endingAt: alignPixel(y)) })
                        ?? separators.above(traits, at: alignPixel(y)) { lines.append(line) }
                    last = traits
                    y += height
                }
                if let last, let line = separators.below(last, endingAt: alignPixel(y), footer: section.footer != nil) {
                    lines.append(line)
                }
                if let footer = section.footer, let cell = placeBox(footer, .footer, always: false) {
                    if plain { rows.append(cell) } else { footers.append(cell) }
                }
                if var cell = headerCell {
                    if flat {
                        // A plain or inset list's header stays at the top while its section is under it.
                        let pinned = max(cell.frame.minY, min(offset + top, alignPixel(y) - cell.frame.height))
                        let moved = pinned - cell.frame.minY
                        cell = ListCell(layout: cell.layout, frame: cell.frame.offsetBy(dx: 0, dy: moved),
                                        content: cell.content.offsetBy(dx: 0, dy: moved))
                    }
                    headers.append(cell)
                }
            }
            scroll.editor.rows = editable
            scroll.editor.rightToLeft = rtl
            scroll.dataRowOrder = dataRows.compactMap(\.rowIdentity)
            scroll.dataRowFrames = dataFrames
            for actions in deferredUpdates.reversed() { engine.appendListUpdates(actions) }
            let below = margins.bottom ?? (flat || sections.last?.footer != nil ? 0 : 20)
            let height = sections.isEmpty ? 0 : y + below
            scroll.contentSize = CGSize(width: viewport.width, height: height)
            if !scroll.hasLaidOut {
                scroll.installedUnderExpandedTitle = engine.navigationRegion?.replacesNonScrollingTitle == true
                scroll.contentOffset = CGPoint(x: 0, y: -top)
                scroll.hasLaidOut = true
            }
            // A new content size clamps in UIScrollView.
            if let overscroll { scroll.contentOffset.y = overscroll }
            scroll.settleTitle()
            scroll.backgroundColor = hidesFill ? nil : sections.isEmpty ? environment.resolved(.systemBackground) : fill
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
            for index in starts.indices where !hidesFill {
                let start = index == 0 ? -2 * viewport.height : starts[index]
                let end = index + 1 < starts.count ? starts[index + 1] : height + 2 * viewport.height
                _ = decoration(CGRect(x: -16, y: start, width: viewport.width + 32, height: end - start), on: scroll, color: fill)
            }
            var preferences: Preferences = [:]
            var identifiedPreferences: [ObjectIdentifier: Preferences] = [:]
            var currentOrder: [ObjectIdentifier] = []
            let visible = CGRect(origin: scroll.contentOffset, size: viewport.size)
            var textLeadingForSeparator: [CGFloat: CGFloat] = [:]
            var carried: UIView?
            @MainActor func render(_ cell: ListCell, header: Bool) {
                let container = decoration(cell.frame, on: scroll)
                // A removed row keeps its cell, hidden (search_transition_binding_update).
                container.isHidden = cell.retired
                let traits = cell.layout.listTraits
                if appearance == .insetGrouped && !separators.square && !header && cell.frame.intersects(visible) {
                    // A card cuts what its rows draw, at its sides and its rounded ends (List memo).
                    // A row out of sight draws no content and needs no clip.
                    nashiSetLayerClipPath(container.layer, SectionCardCorner.outline(container.bounds, corners: cell.corners))
                }
                var backingView: UIView?
                if !header {
                    let backing = decoration(container.bounds, on: container)
                    backingView = backing
                    if (traits.background ?? nil) == nil {
                        let white = UIView(frame: backing.bounds)
                        white.backgroundColor = rowColor
                        backing.addSubview(white)
                    } else {
                        backing.clipsToBounds = true
                    }
                }
                let body = decoration(container.bounds, on: container)
                let drawing = decoration(body.bounds, on: body)
                // A row moves after it is drawn, so that what is drawn goes with it.
                defer {
                    if !header, let identity = cell.layout.rowIdentity,
                       scroll.editor.move(identity, container: container, parts: [backingView, body]) { carried = container }
                }
                guard cell.layout.count > 0, cell.frame.intersects(visible), cell.layout.deferredRow == nil else { return }
                var behind: Preferences = [:]
                if let backing = backingView {
                    behind = scroll.drawBackground(traits, engine: engine, in: backing,
                        frame: cell.frame.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y))
                }
                merge(&preferences, behind)
                let previousDrawingView = engine.drawingView
                let previousTextRecorder = engine.recordRowTextFrame
                engine.drawingView = drawing
                var firstText: CGRect?
                engine.recordRowTextFrame = header ? nil : { frame in
                    if firstText == nil { firstText = frame }
                }
                defer {
                    engine.drawingView = previousDrawingView
                    engine.recordRowTextFrame = previousTextRecorder
                }
                let global = cell.content.offsetBy(dx: viewport.minX - scroll.contentOffset.x, dy: viewport.minY - scroll.contentOffset.y)
                let values = engine.accessibility.row(drawing, isHeader: header) { cell.layout.render(in: global) }
                if let firstText {
                    let edge = rtl ? firstText.maxX : firstText.minX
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
            for row in orderedRows { render(row, header: false) }
            for separator in lines where separator.rect.intersects(visible) {
                // The inter-row separator follows the first text's leading edge;
                // rows without text keep the default inset. Section boundaries span the list.
                var line = separator.rect
                if separator.followsText, let edge = textLeadingForSeparator[line.minY], edge.isFinite {
                    let aligned = min(line.maxX, max(line.minX, edge))
                    if rtl {
                        line.size.width = aligned - line.minX
                    } else {
                        let end = line.maxX
                        line.origin.x = aligned
                        line.size.width = end - aligned
                    }
                }
                let color = separator.tint.map { environment.resolved($0.uiColor) } ?? separatorColor
                _ = decoration(line, on: scroll, color: color)
            }
            for footer in footers { render(footer, header: true) }
            for header in headers { render(header, header: true) }
            if let carried { scroll.bringSubviewToFront(carried) }
            if let region = engine.navigationRegion, region.hasLargeTitle, let title = region.title {
                // The expanded title scrolls with the list, while the inline title remains in the bar.
                let font = UIFont.systemFont(ofSize: 34, weight: .bold)
                let width = min(max(0, viewport.width - 32), ceilPixel((title as NSString).size(withAttributes: [.font: font]).width))
                let titleBlock = ListDecoration(frame: CGRect(x: 0, y: -52, width: viewport.width, height: 52))
                let label = nashiMakeNavigationLabel(CGRect(x: 16, y: 11 / 3, width: width, height: 122 / 3))
                label.text = title
                label.font = font
                label.backgroundColor = .clear
                label.isUserInteractionEnabled = false
                // A pushed screen's scrolling title reads as static text as well as a header.
                if region.isPushed { label.accessibilityTraits = [.header, .staticText] }
                titleBlock.addSubview(label)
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
            scroll.collapsibleTitle = !presentsSearch && engine.navigationRegion?.hasLargeTitle == true ? 52 : 0
            scroll.reviseIndicator()
            // A searchable large-title list has a collapsible 52-point title track.
            // The resting indicator has the track's length less its two 3-point margins.
            let titleTrack: CGFloat = engine.navigationScreen?.search != nil && engine.navigationRegion?.hasLargeTitle == true ? 52 : 0
            let initialLength = max(7, titleTrack - 6)
            let initialIndicator = CGRect(x: viewport.width - 6,
                y: viewport.height - scroll.indicatorBottomExclusion - 3 - initialLength, width: 3, height: initialLength)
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
