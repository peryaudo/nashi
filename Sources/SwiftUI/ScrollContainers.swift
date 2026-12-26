// SPDX-License-Identifier: Apache-2.0

// ScrollView, the lazy stacks and ScrollViewReader: docs/spec/SwiftUI/ScrollContainers.md.

import Foundation
import CoreGraphics
import QuartzCore
import UIKit
internal import NashiRuntime

@frozen public enum Axis: Int8, BitwiseCopyable, CaseIterable, CustomStringConvertible, Equatable, Hashable, Sendable {
    case horizontal, vertical

    public var description: String {
        switch self {
        case .horizontal: "horizontal"
        case .vertical: "vertical"
        }
    }

    @frozen public struct Set: BitwiseCopyable, Equatable, OptionSet, Sendable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static var horizontal: Axis.Set { Axis.Set(rawValue: 1) }
        public static var vertical: Axis.Set { Axis.Set(rawValue: 2) }
    }
}

public nonisolated struct ScrollView<Content> where Content : View {
    public var content: Content
    public var axes: Axis.Set
    public var showsIndicators: Bool

    public nonisolated init(_ axes: Axis.Set = .vertical, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.axes = axes
        self.showsIndicators = true
    }

    public nonisolated init(_ axes: Axis.Set = .vertical, showsIndicators: Bool = true, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.axes = axes
        self.showsIndicators = showsIndicators
    }
}

extension ScrollView: View {
    public var body: some View { nashiUnimplemented("ScrollView.body", returning: EmptyView.self) }
}

// An opaque result needs a return of its own type beside its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public struct PinnedScrollableViews: Equatable, OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static var sectionHeaders: PinnedScrollableViews { PinnedScrollableViews(rawValue: 1) }
    public static var sectionFooters: PinnedScrollableViews { PinnedScrollableViews(rawValue: 2) }
}

public nonisolated struct LazyVStack<Content> where Content : View {
    internal let alignment: HorizontalAlignment
    internal let spacing: CGFloat?
    internal let pinned: PinnedScrollableViews
    internal let content: Content
    public nonisolated init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        self.alignment = alignment
        self.spacing = spacing
        self.pinned = pinnedViews
        self.content = content()
    }
}

extension LazyVStack: View {
    public typealias Body = Never
}

public nonisolated struct LazyHStack<Content> where Content : View {
    internal let alignment: VerticalAlignment
    internal let spacing: CGFloat?
    internal let pinned: PinnedScrollableViews
    internal let content: Content
    public nonisolated init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        self.alignment = alignment
        self.spacing = spacing
        self.pinned = pinnedViews
        self.content = content()
    }
}

extension LazyHStack: View {
    public typealias Body = Never
}

@frozen public nonisolated struct ScrollViewReader<Content> where Content : View {
    public var content: (ScrollViewProxy) -> Content

    public nonisolated init(@ViewBuilder content: @escaping (ScrollViewProxy) -> Content) {
        self.content = content
    }
}

extension ScrollViewReader: View {
    public typealias Body = Never
}

public struct ScrollViewProxy {
    internal let reader: WeakNode

    public func scrollTo<ID>(_ id: ID, anchor: UnitPoint? = nil) where ID : Hashable {
        // Called from an action or a callback of a view, on the main thread.
        nonisolated(unsafe) let identifier = AnyHashable(id)
        nonisolated(unsafe) let reader = reader
        MainActor.assumeIsolated { scroll(to: identifier, anchor: anchor, from: reader) }
    }
}

public struct ScrollIndicatorVisibility: Equatable {
    private let value: Int
    public static var automatic: ScrollIndicatorVisibility { ScrollIndicatorVisibility(value: 0) }
    public static var visible: ScrollIndicatorVisibility { ScrollIndicatorVisibility(value: 1) }
    public static var hidden: ScrollIndicatorVisibility { ScrollIndicatorVisibility(value: 2) }
    public static var never: ScrollIndicatorVisibility { ScrollIndicatorVisibility(value: 3) }
}

private struct IndicatorSettings: EnvironmentKey {
    var vertical = ScrollIndicatorVisibility.automatic
    var horizontal = ScrollIndicatorVisibility.automatic
    static var defaultValue: IndicatorSettings { IndicatorSettings() }
}

private nonisolated struct ScrollIndicatorsView<Content: View>: View, LayoutView {
    let content: Content
    let visibility: ScrollIndicatorVisibility
    let axes: Axis.Set
    var body: Never { NashiRuntime.nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        if axes.contains(.vertical) { environment[IndicatorSettings.self].vertical = visibility }
        if axes.contains(.horizontal) { environment[IndicatorSettings.self].horizontal = visibility }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

public extension View {
    nonisolated func scrollIndicators(_ visibility: ScrollIndicatorVisibility,
                                      axes: Axis.Set = [.vertical, .horizontal]) -> some View {
        ScrollIndicatorsView(content: self, visibility: visibility, axes: axes)
    }
}

// MARK: - Targets of scrollTo

/// Marks the views a container identifies: a `ForEach` element and a view with `id(_:)`.
@MainActor private protocol IdentifyingContainer {}
extension ForEach: IdentifyingContainer where Content: View {}
extension IdentityView: IdentifyingContainer {}

internal struct ScrollTag {
    let node: ObjectIdentifier
    let id: AnyHashable
    /// Whether the view is in a section of a vertical lazy stack whose pinned headers are as wide as it.
    var underWidePinnedHeaders = false
    /// Whether it is one of a scroll target layout's views.
    var inLayout = false
}

/// What a scroll view's content reports while it is laid out, and what its lazy stacks ask of it.
@MainActor internal final class ScrollScope {
    /// The part of the window that shows content, and the part of it that no inset covers.
    /// What the lazy stacks inside build for, nil until the scroll view has drawn.
    var visible: CGRect?
    var pinning: CGRect?
    /// A programmatic jump builds only what it shows, not the rows it passes.
    var jumping = false
    var targets: [(tag: ScrollTag, rect: CGRect)] = []
    var hasLazyRows = false
    weak var state: ScrollState?
    init(visible: CGRect?, pinning: CGRect?) {
        self.visible = visible
        self.pinning = pinning
    }
}

/// Called for each child a container builds: names the child and reports where an identified one is drawn.
@MainActor internal func scrollTagged(_ layout: ViewLayout, container: any ContainerView, child: Child,
                                      node: ViewNode, engine: ViewEngine) -> ViewLayout {
    guard container is any IdentifyingContainer else { return layout }
    node.scrollIdentifier = child.key
    guard engine.scrollScope != nil else { return layout }
    let tag = ScrollTag(node: ObjectIdentifier(node), id: child.key)
    var result = tagged(layout, tag, engine: engine)
    result.members = result.members?.map { tagged($0, tag, engine: engine) }
    return result
}

/// A modifier around a tagged view is a part of the view that is scrolled to.
@MainActor internal func retagged(_ layout: ViewLayout, like original: ViewLayout, engine: ViewEngine) -> ViewLayout {
    guard let tag = original.scrollTag else { return layout }
    return tagged(layout, tag, engine: engine)
}

@MainActor private func tagged(_ layout: ViewLayout, _ tag: ScrollTag, engine: ViewEngine) -> ViewLayout {
    var result = layout
    let draw = layout.draw
    result.scrollTag = tag
    result.draw = { [weak engine] rect, proposal in
        engine?.scrollScope?.targets.append((tag, rect))
        return draw(rect, proposal)
    }
    return result
}

// MARK: - The scroll view

@MainActor internal final class ScrollState {
    let container = ScrollViewContainer(frame: .zero)
    /// The targets of the last pass, in the content's coordinates.
    var targets: [(tag: ScrollTag, rect: CGRect)] = []
    var pending: ScrollRequest?
    /// The reader's call that `pending` holds, if it was made from the view's appearing.
    var appearingCall: (id: AnyHashable, anchor: UnitPoint?)?
    let placement = ScrollPlacement()
    var installed = false
    /// The pass of the engine that first showed the view.
    var firstRender = 0

    func contains(_ id: AnyHashable) -> Bool { targets.contains { $0.tag.id == id } }

    /// Asks the next pass to scroll. A call in the pass that first shows the view is one from its appearing.
    func scroll(to id: AnyHashable, anchor: UnitPoint?, engine: ViewEngine) {
        pending = scrollRead(id, anchor: anchor)
        appearingCall = engine.isRendering && engine.renderCount == firstRender ? (id, anchor) : nil
        engine.invalidate()
    }
}

/// The frame of the first view with `id`: its parts together.
@MainActor internal func scrollTargetFrame(of id: AnyHashable, in targets: [(tag: ScrollTag, rect: CGRect)]) -> CGRect? {
    guard let start = targets.firstIndex(where: { $0.tag.id == id }) else { return nil }
    let first = targets[start]
    // Views that share an identity are apart from each other; only the first is meant.
    return targets[start...].prefix { $0.tag.node == first.tag.node }.reduce(first.rect) { $0.union($1.rect) }
}

/// One axis of `scrollTo`. `lead` and `trail` are the insets and `length` the scroll view's length. With no
/// anchor, a `covering` scroll shows the start and then the end, so that a longer view ends at the end.
/// An anchor is a unit point of the view inside its insets, or of its `wholeLength` from the leading inset on.
internal func scrolledOffset(_ offset: CGFloat, start: CGFloat, extent: CGFloat, anchor: CGFloat?,
                             length: CGFloat, content: CGFloat, lead: CGFloat, trail: CGFloat,
                             covering: Bool = false, wholeLength: Bool = false) -> CGFloat {
    var result = offset
    if let anchor {
        result = start + anchor * extent - (lead + anchor * (wholeLength ? length : length - lead - trail))
    } else if covering {
        result = max(min(offset, start - lead), start + extent - (length - trail))
    } else if start + extent > offset + length - trail {
        result = start + extent - (length - trail)
    } else if start < offset + lead {
        result = start - lead
    }
    guard result.isFinite else { return offset }
    return min(max(result, -lead), max(-lead, content - length + trail))
}

/// The views a scroll view holds are of private classes, as the simulator's trees show; only the mark
/// inside an indicator is a `UIView` (Tests/SwipeApp).
private final class ScrollContentView: UIView {
    // The frame is the content's; what is drawn beyond it takes touches as far as the scroll view shows it.
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool { true }
}
private final class ScrollIndicatorFrame: UIView {}

/// The portion of the screen's upper corner clearance that overlaps the viewport.
@MainActor
internal func scrollIndicatorTopClearance(for viewport: CGRect, in window: UIWindow?) -> CGFloat {
    guard let window else { return 0 }
    return max(0, 62 - max(0, viewport.minY - window.bounds.minY))
}


@MainActor internal final class ScrollViewContainer: UIScrollView {
    var insets = UIEdgeInsets.zero
    var alignmentExtension: CGFloat = 0
    private var verticalIndicatorInsets = UIEdgeInsets.zero
    /// The insets before a collapsed large title took its 52 points off the top one.
    var expanded = UIEdgeInsets.zero
    /// The safe area at the sides, which no content inset covers.
    var sideSafe = UIEdgeInsets.zero
    var axes = Axis.Set.vertical {
        didSet { fingerAxes = (axes.contains(.horizontal), axes.contains(.vertical)) }
    }
    var shows = (vertical: true, horizontal: false)
    weak var engine: ViewEngine?
    /// Set while the framework itself moves the content.
    var updating = false
    /// The indicators show while a finger moves the content, and are gone once it lifts.
    var draggedByFinger = false
    /// Whether the offset has ever changed: until then an indicator keeps its first, shortest frame.
    private var hasMoved = false
    private var previousCompactHeight: Bool?
    /// The indicators' frames and what they were taken from. A change of the content alone keeps them.
    private var measured: (offset: CGPoint, size: CGSize, insets: UIEdgeInsets, card: UIEdgeInsets, topClearance: CGFloat,
                           vertical: CGRect?, horizontal: CGRect?)?
    var carriesTitle = false
    private(set) var titleCollapsed = false

    override var adjustedContentInset: UIEdgeInsets { insets }
    override var verticalScrollIndicatorInsets: UIEdgeInsets {
        get { verticalIndicatorInsets }
        set {
            verticalIndicatorInsets = newValue
            measured = nil
            engine?.requestLayout(of: "ScrollView", because: "its vertical indicator insets changed")
        }
    }
    override var safeAreaInsets: UIEdgeInsets {
        UIEdgeInsets(top: insets.top, left: max(insets.left, sideSafe.left),
                     bottom: insets.bottom, right: max(insets.right, sideSafe.right))
    }
    override var showsVerticalScrollIndicator: Bool {
        get { shows.vertical }
        set { shows.vertical = newValue }
    }
    override var showsHorizontalScrollIndicator: Bool {
        get { shows.horizontal }
        set { shows.horizontal = newValue }
    }

    override var contentOffset: CGPoint {
        get { bounds.origin }
        set {
            precondition(newValue.x.isFinite && newValue.y.isFinite)
            let scale = UIScreen.main.scale
            var offset = CGPoint(x: (newValue.x * scale).rounded() / scale, y: (newValue.y * scale).rounded() / scale)
            guard offset != bounds.origin else { return }
            if !updating && carriesTitle {
                // The title's 52 points collapse or return, and the offset moves by as much.
                let collapses = offset.y + expanded.top >= 52
                if collapses != titleCollapsed { offset.y += collapses ? 52 : -52 }
                titleCollapsed = collapses
            }
            bounds.origin = offset
            hasMoved = true
            if !updating { engine?.invalidate() }
        }
    }

    override func setContentOffset(_ contentOffset: CGPoint, animated: Bool) {
        animatingScroll(self, animated: animated) { self.contentOffset = contentOffset }
    }

    /// A large title that a turn to a compact height took inline stays collapsed after the turn back.
    func turned(compact: Bool) {
        // The scroll view in ListIndicatorApp's cover takes a new thumb on the turn
        // with an unchanged content offset.
        if let previousCompactHeight, previousCompactHeight != compact { hasMoved = true }
        previousCompactHeight = compact
        if carriesTitle && compact { titleCollapsed = true }
    }

    func settleTitle() {
        titleCollapsed = carriesTitle && bounds.origin.y + expanded.top >= 52
    }

    // The framework lays out the content and the indicators.
    override func layoutSubviews() {}

    /// The indicators of the ScrollContainers memo, S21. `side` is how far the view ends short of the screen's
    /// trailing edge, and `card` what a list's rounded card takes from the ends of a track across.
    func addIndicators(topClearance: CGFloat, screenBottom: Bool, largeTitle: Bool, side: CGFloat, card: UIEdgeInsets, dark: Bool) {
        let offset = contentOffset
        let scale = UIScreen.main.scale
        func align(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        func thumb(_ viewport: CGFloat, _ content: CGFloat, _ lead: CGFloat, _ trail: CGFloat,
                   _ position: CGFloat, _ first: CGFloat, _ last: CGFloat) -> (start: CGFloat, length: CGFloat)? {
            let total = content + lead + trail
            let distance = total - viewport
            let track = max(0, viewport - first - last - 6)
            guard track > 0 else { return nil }
            let end = first + 3 + track
            guard hasMoved else { return (align(end - min(7, track)), min(7, track)) }
            guard distance > 0 else {
                // Content that fits: as long as the content, less what the offset is away from its rest.
                let length = min(track, max(7, align(total - first - last - 6 - abs(position + lead))))
                return (align(end - length), length)
            }
            let length = max(36, align(track * viewport / total))
            let progress = min(1, max(0, (position + lead) / distance))
            return (align(first + 3 + (track - length) * progress), length)
        }
        let overflowsDown = contentSize.height + insets.top + insets.bottom > bounds.height
        let overflowsAcross = contentSize.width + insets.left + insets.right > bounds.width
        let kept = measured.flatMap {
            $0.offset == offset && $0.size == bounds.size && $0.insets == insets && $0.card == card
                && $0.topClearance == topClearance
                && ($0.vertical != nil) == shows.vertical && ($0.horizontal != nil) == shows.horizontal ? $0 : nil
        }
        var vertical = kept?.vertical, horizontal = kept?.horizontal
        let corner: CGFloat = screenBottom ? 62 : 0
        if kept == nil {
            // The track begins under a large title's collapsed bar, also while the title is expanded
            // (SwiftUI/List/indicator_scroll_view).
            var first = largeTitle && !titleCollapsed ? insets.top - 52 : insets.top
            // As at the bottom, the screen's corners are kept clear at the top, in either orientation.
            first = max(first, topClearance)
            var last = insets.bottom > 0 ? max(insets.bottom, corner) : insets.bottom
            // A view that ends short of the screen's side clears only that much less of its corner.
            if side > 0 {
                first = min(first, max(0, 62 - side))
                last = min(last, max(0, 62 - side))
            }
            if shows.vertical, let y = thumb(bounds.height, contentSize.height, insets.top, insets.bottom, offset.y,
                                             first + verticalIndicatorInsets.top, last + verticalIndicatorInsets.bottom) {
                vertical = CGRect(x: offset.x + bounds.width - 6 - verticalIndicatorInsets.right,
                                  y: offset.y + y.start, width: 3, height: y.length)
            }
            // Once moved, where the content runs on downward, the track across leaves the other indicator its 3 points.
            let other: CGFloat = hasMoved && shows.vertical && overflowsDown ? 3 : 0
            if shows.horizontal, let x = thumb(bounds.width, contentSize.width, insets.left, insets.right, offset.x,
                                               max(insets.left, corner, card.left),
                                               max(insets.right, corner, card.right, other)) {
                horizontal = CGRect(x: offset.x + x.start, y: offset.y + bounds.height - 6, width: x.length, height: 3)
            }
            measured = (offset, bounds.size, insets, card, topClearance, vertical, horizontal)
        }
        for (frame, overflows) in [(vertical, overflowsDown), (horizontal, overflowsAcross)] {
            guard let rect = frame else { continue }
            let indicator = ScrollIndicatorFrame(frame: rect)
            indicator.alpha = draggedByFinger && overflows ? 1 : 0
            indicator.isUserInteractionEnabled = false
            let mark = UIView(frame: indicator.bounds)
            mark.backgroundColor = dark ? UIColor(white: 1, alpha: 0.5) : UIColor(red: 0, green: 0, blue: 0, alpha: 0.35)
            mark.layer.cornerRadius = 1.5
            indicator.addSubview(mark)
            addSubview(indicator)
        }
    }
}

/// The expanded title of a navigation screen, which scrolls with a list or a scroll view while the bar
/// keeps the inline one.
@MainActor internal func fillScrollingTitle(_ block: UIView, title: String, width available: CGFloat, pushed: Bool) {
    let font = UIFont.systemFont(ofSize: 34, weight: .bold)
    let scale = UIScreen.main.scale
    let measured = (title as NSString).size(withAttributes: [.font: font]).width
    let width = min(max(0, available - 32), (measured * scale).rounded(.up) / scale)
    let label = nashiMakeNavigationLabel(CGRect(x: 16, y: 11 / 3, width: width, height: 122 / 3))
    label.text = title
    label.font = font
    label.backgroundColor = .clear
    label.isUserInteractionEnabled = false
    // A pushed screen's scrolling title reads as static text as well as a header.
    if pushed { label.accessibilityTraits = [.header, .staticText] }
    block.addSubview(label)
}

extension ScrollView: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let state = node.updateValue as? ScrollState ?? ScrollState()
        node.updateValue = state
        // Only a list applies content margins.
        let margins = environment.listContentMargins.values
        if margins.contains(where: { [$0.top, $0.leading, $0.bottom, $0.trailing].contains { ($0 ?? 0) != 0 } }) {
            nashiUnimplemented("ScrollView.contentMargins")
        }
        let settings = environment[IndicatorSettings.self]
        func shows(_ axis: Axis.Set, _ setting: ScrollIndicatorVisibility) -> Bool {
            guard axes.contains(axis) else { return false }
            if setting == .visible { return true }
            return setting == .automatic && showsIndicators
        }
        let indicators = (vertical: shows(.vertical, settings.vertical), horizontal: shows(.horizontal, settings.horizontal))
        var inner = environment
        // A scroll view keeps the setting of the axes it scrolls on from the views inside.
        if axes.contains(.vertical) { inner[IndicatorSettings.self].vertical = .automatic }
        if axes.contains(.horizontal) { inner[IndicatorSettings.self].horizontal = .automatic }

        inner.scrollSettings.release()
        let outer = engine.scrollScope
        let scope = ScrollScope(visible: nil, pinning: nil)
        scope.state = state
        engine.scrollScope = scope
        let built = EvaluationContext.overlaysContent.withValue(false) {
            stackAxis.$value.withValue(false) {
                dividerAxis.$value.withValue(false) {
                    engine.build(content, node: node.child(0), environment: inner, revision: revision)
                }
            }
        }
        engine.scrollScope = outer
        let members = built.members ?? [built]
        let child = members.count > 1
            ? stackLayout(members, axis: false, spacing: nil, alignment: .center, environment: inner)
            : members.first ?? built

        let horizontal = axes.contains(.horizontal), vertical = axes.contains(.vertical)
        let free = CGFloat.nan
        func proposal(_ size: CGSize) -> CGSize {
            if !horizontal && !vertical { return size }
            return CGSize(width: horizontal ? free : size.width, height: vertical ? free : size.height)
        }
        @MainActor func contentSize(_ offer: CGSize) -> CGSize {
            let previous = engine.scrollScope
            engine.scrollScope = scope
            defer { engine.scrollScope = previous }
            // With no axis to scroll along, the content's place is the scroll view's own.
            if !horizontal && !vertical { return CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height)) }
            if child.count == 0 {
                return CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
            }
            return child.size(offer)
        }
        @MainActor func size(_ offer: CGSize) -> CGSize {
            if !horizontal && !vertical { return CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height)) }
            let content = contentSize(proposal(offer))
            func along(_ offered: CGFloat, _ own: CGFloat) -> CGFloat {
                offered.isNaN || offered == .greatestFiniteMagnitude ? own : max(0, offered)
            }
            return CGSize(width: horizontal ? along(offer.width, content.width) : content.width,
                          height: vertical ? along(offer.height, content.height) : content.height)
        }

        return ViewLayout(count: 1, isScrollingList: vertical, sizing: size, draw: { rect, proposed in
            guard let host = engine.host, !HiddenLayout.active else { return [:] }
            var safe = engine.addedArea?.container ?? engine.navigationRegion?.insets ?? engine.detachedSheetInsets ?? host.safeAreaInsets
            let area = engine.safeArea(of: host)
            if area.keyboard > area.container.bottom { safe.bottom = area.insets(endingAt: rect.maxY).bottom }
            var viewport = backgroundReach(rect, host: area.frame, safe: safe)
            // A scroll view that only goes down reaches the screen's sides, as a list does.
            var sideSafe = UIEdgeInsets.zero
            if vertical && !horizontal {
                sideSafe = engine.sideSafeArea(of: rect, host: host)
                let left = min(viewport.minX, rect.minX - sideSafe.left)
                let right = max(viewport.maxX, rect.maxX + sideSafe.right)
                viewport.origin.x = left
                viewport.size.width = right - left
            }
            var insets = UIEdgeInsets.zero
            if vertical {
                insets.top = rect.minY - viewport.minY
                insets.bottom = viewport.maxY - rect.maxY
            }
            if horizontal {
                insets.left = rect.minX - viewport.minX
                insets.right = viewport.maxX - rect.maxX
            }
            let scroll = state.container
            scroll.engine = engine
            scroll.axes = axes
            scroll.shows = indicators
            scroll.updating = true
            defer { scroll.updating = false }
            let previousSize = CGSize(width: scroll.bounds.width, height: scroll.bounds.height - scroll.alignmentExtension)
            let previousOffset = scroll.contentOffset
            let destination = engine.drawingView ?? host
            scroll.tintColor = engine.tabInsets == nil ? nil : environment.tintColor
            destination.addSubview(scroll)
            engine.listContainers.append(scroll)
            scroll.frame = destination.convert(viewport, from: host.window)

            let atRest = CGPoint(x: -insets.left, y: -insets.top)
            var offset = state.installed ? previousOffset : atRest
            // An inset that changes keeps the content where it was against it.
            let moved = state.installed && scroll.expanded != insets
            if moved {
                offset.x += scroll.expanded.left - insets.left
                offset.y += scroll.expanded.top - insets.top
            }
            scroll.expanded = insets
            scroll.sideSafe = sideSafe
            scroll.turned(compact: host.traitCollection.verticalSizeClass == .compact)
            scroll.carriesTitle = vertical && engine.navigationRegion?.title != nil
            var adjusted = insets
            if scroll.carriesTitle && scroll.titleCollapsed { adjusted.top -= 52 }
            scroll.insets = adjusted

            // Content longer than the proposal across the axes is not offered its own length back.
            var offered = rect.size
            if !horizontal && proposed.width < offered.width { offered.width = proposed.width }
            if !vertical && proposed.height < offered.height { offered.height = proposed.height }
            let offer = proposal(offered)
            // Where the content sits in the scroll view's own coordinates at offset zero.
            func placement(_ content: CGSize) -> CGPoint {
                func centered(_ available: CGFloat, _ own: CGFloat, along: Bool) -> CGFloat {
                    if along && !(horizontal && vertical) { return 0 }
                    return along ? max(0, (available - own) / 2) : (available - own) / 2
                }
                let x = rect.minX - viewport.minX - insets.left + centered(rect.width, content.width, along: horizontal)
                let y = rect.minY - viewport.minY - insets.top + centered(rect.height, content.height, along: vertical)
                return CGPoint(x: x, y: y)
            }
            func clamped(_ point: CGPoint, _ content: CGSize) -> CGPoint {
                func limit(_ value: CGFloat, _ length: CGFloat, _ total: CGFloat, _ lead: CGFloat, _ trail: CGFloat) -> CGFloat {
                    min(max(value, -lead), max(-lead, total - length + trail))
                }
                return CGPoint(x: horizontal ? limit(point.x, viewport.width, content.width, adjusted.left, adjusted.right) : atRest.x,
                               y: vertical ? limit(point.y, viewport.height, content.height, adjusted.top, adjusted.bottom) : -adjusted.top)
            }

            let region = NavigationRegion(frame: rect, insets: .zero, hasLargeTitle: false, title: nil,
                                          replacesNonScrollingTitle: false, isPushed: false,
                                          rowInteractionBounds: engine.navigationRegion?.rowInteractionBounds?.intersection(viewport) ?? viewport)
            @MainActor func render(at offset: CGPoint, content: CGSize, into view: UIView, jumping: Bool) -> Preferences {
                let previous = (engine.scrollScope, engine.drawingView, engine.navigationRegion, engine.drawsScrolledContent)
                defer { (engine.scrollScope, engine.drawingView, engine.navigationRegion, engine.drawsScrolledContent) = previous }
                engine.drawsScrolledContent = true
                var visible = viewport
                // A scroll view that nothing of an outer one shows still builds what its own extent holds
                // (built_at_first_columns).
                if let outer = previous.0?.visible, !visible.intersection(outer).isEmpty {
                    visible = visible.intersection(outer)
                }
                scope.visible = visible
                scope.pinning = rect
                scope.jumping = jumping
                scope.targets = []
                engine.scrollScope = scope
                engine.drawingView = view
                engine.navigationRegion = region
                let place = placement(content)
                let frame = CGRect(x: viewport.minX + place.x - offset.x, y: viewport.minY + place.y - offset.y,
                                   width: content.width, height: content.height)
                return child.count == 0 ? [:] : child.render(in: frame, proposal: offer)
            }
            @MainActor func targets(at offset: CGPoint) -> [(tag: ScrollTag, rect: CGRect)] {
                scope.targets.map { ($0.tag, $0.rect.offsetBy(dx: offset.x - viewport.minX, dy: offset.y - viewport.minY)) }
            }

            var content = contentSize(offer)
            let old = (offset: previousOffset, installed: state.installed)
            // An offset the app set stays until the content or the view changes, as in UIScrollView.
            if !state.installed || moved || content != scroll.contentSize || previousSize != viewport.size {
                offset = clamped(offset, content)
            }
            var pass = ScrollPass(viewport: viewport.size, content: content, insets: adjusted, axes: axes)
            offset = state.placement.place(offset, in: pass, old: old, lazy: scope.hasLazyRows,
                settings: environment.scrollSettings, environment: environment,
                animation: engine.animation.transaction.animation, request: &state.pending)
            scroll.contentSize = content
            scroll.contentOffset = offset
            var jumping = false
            let appearingCall = state.appearingCall
            state.appearingCall = nil
            if let pending = state.pending {
                state.pending = nil
                // Rows a jump builds may move the target: lay out unseen until it rests.
                let start = offset
                state.placement.begin(pending, at: start)
                for _ in 0..<4 {
                    let scratch = UIView(frame: .zero)
                    _ = engine.measuringRows {
                        HiddenLayout.$active.withValue(true) {
                            render(at: offset, content: content, into: scratch, jumping: jumping)
                        }
                    }
                    jumping = true
                    content = contentSize(offer)
                    pass.content = content
                    let found = targets(at: offset)
                    guard var next = pending.offset(from: start, targets: found, pass: pass) else { break }
                    // ScrollContainers memo, S20: the recorded call from onAppear with a middle anchor. A bottom one
                    // follows S15 (SwiftUI/OverlaysAndBackgrounds/scrolled_bottom_edge_after_scroll_to).
                    if vertical, let call = appearingCall, let anchor = call.anchor, anchor.y == 0.5,
                       found.first(where: { $0.tag.id == call.id })?.tag.underWidePinnedHeaders == true,
                       let target = scrollTargetFrame(of: call.id, in: found) {
                        next.y = scrolledOffset(start.y, start: target.minY, extent: target.height, anchor: anchor.y,
                            length: viewport.height, content: content.height, lead: adjusted.top,
                            trail: adjusted.bottom, wholeLength: true)
                    }
                    if next == offset { break }
                    offset = next
                }
                scroll.contentSize = content
                scroll.contentOffset = offset
                scroll.settleTitle()
            }
            // A short aligned scroll view represents the unused space above its content
            // in the leading inset and extends its backing viewport by the same amount.
            var extensionHeight: CGFloat = 0
            if vertical, pass.isShort(.vertical), let anchor = environment.scrollSettings.anchor(for: .alignment) {
                extensionHeight = max(0, pass.rest.y - pass.anchored(anchor).y)
            }
            let placedOffset = scroll.contentOffset
            scroll.alignmentExtension = extensionHeight
            scroll.frame.size.height = viewport.height + extensionHeight
            scroll.insets.top = adjusted.top + extensionHeight
            scroll.adoptAdjustedContentInset()
            scroll.contentOffset = placedOffset
            // The indicators take the tint; nil gives the inherited one back.
            scroll.tintColor = environment.tintColor
            if !state.installed { state.firstRender = engine.renderCount }
            state.installed = true
            for view in scroll.subviews { view.removeFromSuperview() }
            let holder = ScrollContentView(frame: CGRect(origin: placement(content), size: content))
            scroll.addSubview(holder)
            engine.accessibility.container(in: viewport)
            let regionsBefore = engine.tapRegions.count
            let preferences = render(at: scroll.contentOffset, content: content, into: holder, jumping: jumping)
            state.targets = targets(at: scroll.contentOffset)
            state.placement.finish(scroll, targets: state.targets, environment: environment)
            // A tap reaches only what the scroll view shows.
            let mask = ViewEngine.HitMask(rect: viewport, path: Path(CGRect(origin: .zero, size: viewport.size)), evenOdd: false)
            for index in engine.tapRegions.indices.dropFirst(regionsBefore) { engine.tapRegions[index].masks.append(mask) }
            // Rows that were built may have changed the estimate.
            let after = contentSize(offer)
            if after != content {
                engine.requestLayout(of: "\(Self.self)",
                                     because: "its content size went from \(content) to \(after)")
                content = after
                scroll.contentSize = content
            }
            if let title = engine.navigationRegion?.title, engine.navigationRegion?.hasLargeTitle == true, vertical {
                let block = UIView(frame: CGRect(x: 0, y: -52, width: viewport.width, height: 52))
                fillScrollingTitle(block, title: title, width: viewport.width, pushed: engine.navigationRegion?.isPushed == true)
                block.alpha = scroll.titleCollapsed ? 0 : 1
                scroll.addSubview(block)
                if scroll.titleCollapsed, let bar = engine.navigationMount?.bar {
                    bar.frame.size.height = 54
                }
                if scroll.contentOffset.y > -adjusted.top {
                    engine.navigationMount?.scrolledContent = (scroll.titleCollapsed, environment.resolved(.systemBackground))
                }
            }
            var card = UIEdgeInsets.zero
            if let row = engine.rowCard {
                card.left = max(0, SectionCardCorner.radius - (viewport.minX - row.minX))
                card.right = max(0, SectionCardCorner.radius - (row.maxX - viewport.maxX))
            }
            if vertical, let navigation = engine.navigationRegion, navigation.isPushed, !navigation.hasLargeTitle,
               let bar = engine.navigationMount?.bar, bar.superview != nil, !bar.isHidden,
               viewport.minY <= navigation.frame.minY, viewport.maxY > navigation.frame.minY + navigation.insets.top {
                addInlineNavigationEdgeEffect(to: scroll)
            }
            if vertical, let barTop = engine.tabBarTop {
                addTabBarEdgeEffect(to: scroll, viewport: viewport, barTop: barTop)
            }
            let topClearance = safe.top + safe.bottom > 0
                ? scrollIndicatorTopClearance(for: viewport, in: host.window) : 0
            scroll.addIndicators(topClearance: topClearance,
                                 screenBottom: viewport.maxY >= area.frame.maxY && safe.bottom > 0,
                                 largeTitle: vertical && engine.navigationRegion?.hasLargeTitle == true,
                                 side: area.frame.maxX - viewport.maxX, card: card,
                                 dark: environment.colorScheme == .dark)
            return preferences
        })
    }
}

extension ViewEngine {
    /// Runs `body` with rows built to be measured: they neither appear nor deliver anything.
    func measuringRows<T>(_ body: () -> T) -> T {
        let previous = isMeasuringListRow
        isMeasuringListRow = true
        defer { isMeasuringListRow = previous }
        return body()
    }
}

// MARK: - The reader

private struct ReaderContent<Content: View>: View {
    let content: (ScrollViewProxy) -> Content
    let proxy: ScrollViewProxy
    var body: some View { content(proxy) }
}

/// The reader's node keeps the scroll view around it, which a reader without one of its own scrolls.
@MainActor private final class ReaderState {
    weak var enclosing: ScrollState?
}

extension ScrollViewReader: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let state = node.updateValue as? ReaderState ?? ReaderState()
        node.updateValue = state
        state.enclosing = engine.scrollScope?.state
        let view = ReaderContent(content: content, proxy: ScrollViewProxy(reader: WeakNode(node)))
        return engine.build(view, node: node.child(0), environment: environment, revision: revision)
    }
}

/// The scroll views and lists under a node, outermost first.
@MainActor private func scrollViews(under node: ViewNode, into found: inout [ViewNode]) {
    if node.updateValue is ScrollState || node.listScroll != nil { found.append(node) }
    for child in node.orderedChildren { scrollViews(under: child, into: &found) }
}

@MainActor private func scroll(to id: AnyHashable, anchor: UnitPoint?, from reader: WeakNode) {
    guard let node = reader.value, let engine = node.engine else { return }
    var found: [ViewNode] = []
    scrollViews(under: node, into: &found)
    for candidate in found {
        if let state = candidate.updateValue as? ScrollState {
            guard state.contains(id) || revealGridSections(under: candidate) else { continue }
            state.scroll(to: id, anchor: anchor, engine: engine)
            return
        }
        if let list = candidate.listScroll, let row = listRow(of: id, list: list, under: candidate) {
            scrollList(list, to: row, anchor: anchor)
            return
        }
    }
    if found.isEmpty, let state = (node.updateValue as? ReaderState)?.enclosing, state.contains(id) {
        state.scroll(to: id, anchor: anchor, engine: engine)
    }
}

/// The row of a list that holds the view identified by `id`.
@MainActor private func listRow(of id: AnyHashable, list: ListScrollContainer, under node: ViewNode) -> ObjectIdentifier? {
    var path: [ViewNode] = []
    func rowBelow(_ node: ViewNode) -> ObjectIdentifier? {
        if list.dataRowFrames[ObjectIdentifier(node)] != nil { return ObjectIdentifier(node) }
        return node.orderedChildren.lazy.compactMap(rowBelow).first
    }
    func search(_ node: ViewNode) -> ObjectIdentifier? {
        path.append(node)
        defer { path.removeLast() }
        if node.scrollIdentifier == id {
            if let row = path.reversed().first(where: { list.dataRowFrames[ObjectIdentifier($0)] != nil }) {
                return ObjectIdentifier(row)
            }
            if let row = rowBelow(node) { return row }
        }
        // What a scroll view inside a row holds is that scroll view's to show.
        if node.updateValue is ScrollState { return nil }
        return node.orderedChildren.lazy.compactMap(search).first
    }
    return search(node)
}

// The list lays out after the caller returns, and the rows it then measures may move the target.
@MainActor private func scrollList(_ list: ListScrollContainer, to row: ObjectIdentifier, anchor: UnitPoint?) {
    RunLoop.main.perform {
        MainActor.assumeIsolated {
            bring(row, of: list, anchor: anchor)
            list.window?.layoutIfNeeded()
            bring(row, of: list, anchor: anchor)
        }
    }
}

@MainActor private func bring(_ row: ObjectIdentifier, of list: ListScrollContainer, anchor: UnitPoint?) {
    guard let target = list.dataRowFrames[row] else { return }
    let insets = list.adjustedContentInset
    let y = scrolledOffset(list.contentOffset.y, start: target.minY, extent: target.height, anchor: anchor?.y,
                           length: list.bounds.height, content: list.contentSize.height,
                           lead: insets.top, trail: insets.bottom)
    list.contentOffset = CGPoint(x: list.contentOffset.x, y: y)
}

// MARK: - Touches

extension ViewEngine {
    /// The view under `point` in a scroll view whose navigation screen takes no touches itself, so that
    /// a finger still finds what it can scroll.
    func scrollViewHit(_ point: CGPoint, from host: UIView, with event: UIEvent?) -> UIView? {
        // The inner of two nested scroll views is listed after the outer.
        for case let scroll as ScrollViewContainer in listContainers.reversed() {
            if let hit = scroll.hitTest(scroll.convert(point, from: host), with: event) { return hit }
        }
        return nil
    }
}

// MARK: - Lazy stacks

/// A view whose children a lazy stack takes as its own rows.
@MainActor private protocol FlattenedView {}
extension ForEach: FlattenedView where Content: View {}
extension Group: FlattenedView where Content: View {}
extension TupleView: FlattenedView {}
extension Optional: FlattenedView where Wrapped: View {}
extension AnyView: FlattenedView {}
extension EmptyView: FlattenedView {}

@MainActor private protocol FlattenedSection {
    var parts: (header: any View, content: any View, footer: any View)? { get }
}
extension Section: FlattenedSection {
    var parts: (header: any View, content: any View, footer: any View)? {
        guard let header = header as? any View, let content = content as? any View else { return nil }
        return (header, content, footer.flatMap { $0 as? any View } ?? EmptyView())
    }
}

/// A modifier that a lazy stack puts on each row of the collection under it, as SwiftUI does for a ForEach.
@MainActor internal protocol RowModifier {
    static var rowsType: any View.Type { get }
    var rows: any View { get }
    func modifying(_ row: any View) -> any View
    func rowEnvironment(_ environment: EnvironmentValues) -> EnvironmentValues
}
extension RowModifier {
    func rowEnvironment(_ environment: EnvironmentValues) -> EnvironmentValues { environment }
}
extension LayoutModifierView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { LayoutModifierView<Row>(content: row, operation: operation) }
        return apply(row)
    }
}
extension EnvironmentValueView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { EnvironmentValueView<Row, Value>(content: row, keyPath: keyPath, value: value) }
        return apply(row)
    }
    func rowEnvironment(_ environment: EnvironmentValues) -> EnvironmentValues {
        var next = environment
        next[keyPath: keyPath] = value
        return next
    }
}
extension EnvironmentView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            EnvironmentView<Row, Value>(content: row, keyPath: keyPath, transform: transform, closureOwner: closureOwner)
        }
        return apply(row)
    }
    func rowEnvironment(_ environment: EnvironmentValues) -> EnvironmentValues {
        var next = environment
        transform(&next[keyPath: keyPath])
        return next
    }
}
extension StyleLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            StyleLayoutView<Row, Style>(content: row, style: style, edges: edges, inFront: inFront)
        }
        return apply(row)
    }
}
extension LayeredLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            LayeredLayoutView<Row, Background>(content: row, background: background, alignment: alignment, inFront: inFront)
        }
        return apply(row)
    }
}
extension ContentShapeLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ContentShapeLayoutView<Row, S>(content: row, shape: shape, eoFill: eoFill) }
        return apply(row)
    }
}
extension AppearanceView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { AppearanceView<Row>(content: row, appear: appear, disappear: disappear) }
        return apply(row)
    }
}
extension ChangeView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            ChangeView<Row, Value>(content: row, value: value, initial: initial,
                                   usesPreviousAction: usesPreviousAction, action: action)
        }
        return apply(row)
    }
}
extension ReceiveView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ReceiveView<Row, P>(content: row, publisher: publisher, action: action) }
        return apply(row)
    }
}
extension TapLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            TapLayoutView<Row>(content: row, count: count, action: action, isButton: isButton, marksBarButton: marksBarButton, press: press)
        }
        return apply(row)
    }
}
extension BlurLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { BlurLayoutView<Row>(content: row, radius: radius, opaque: opaque) }
        return apply(row)
    }
}
extension AppearanceEffectView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            let effect: AppearanceEffectView<Row>.Effect = switch self.effect {
            case let .animation(animation): .animation(animation)
            case let .disabled(disabled): .disabled(disabled)
            case let .flips(flips): .flips(flips)
            case let .offset(offset): .offset(offset)
            case let .opacity(opacity): .opacity(opacity)
            }
            return AppearanceEffectView<Row>(content: row, effect: effect)
        }
        return apply(row)
    }
}
extension PreferenceView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { PreferenceView<Row, Key>(content: row, value: value) }
        return apply(row)
    }
}
extension ScrollIndicatorsView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ScrollIndicatorsView<Row>(content: row, visibility: visibility, axes: axes) }
        return apply(row)
    }
}
extension ValueAnimationView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ValueAnimationView<Row, Value>(content: row, animation: animation, value: value) }
        return apply(row)
    }
}
extension EffectView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            let effect: EffectView<Row>.Effect = switch self.effect {
            case .clip: .clip
            case let .clipShape(shape, style): .clipShape(shape, style)
            case let .shadow(color, radius, x, y): .shadow(color, radius: radius, x: x, y: y)
            case let .scale(x, y, anchor): .scale(x: x, y: y, anchor: anchor)
            case let .rotation(angle, anchor): .rotation(angle, anchor: anchor)
            case let .brightness(amount): .brightness(amount)
            case let .saturation(amount): .saturation(amount)
            case let .position(point): .position(point)
            case let .zIndex(value): .zIndex(value)
            case let .hitTesting(enabled): .hitTesting(enabled)
            }
            return EffectView<Row>(content: row, effect: effect)
        }
        return apply(row)
    }
}
extension ContentShapeKindView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ContentShapeKindView<Row, S>(content: row, kind: kind, shape: shape, eoFill: eoFill) }
        return apply(row)
    }
}
extension PickerStyleLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { PickerStyleLayoutView<Row, Style>(content: row, style: style) }
        return apply(row)
    }
}
extension ProgressStyleLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ProgressStyleLayoutView<Row, Style>(content: row, style: style) }
        return apply(row)
    }
}
extension ListTraitView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ListTraitView<Row>(content: row, traits: traits) }
        return apply(row)
    }
}
extension TagLayoutView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { TagLayoutView<Row, Tag>(content: row, tag: tag, includeOptional: includeOptional) }
        return apply(row)
    }
}
extension BadgeView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { BadgeView<Row>(content: row, badge: badge) }
        return apply(row)
    }
}
extension PreferenceObserver: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { PreferenceObserver<Row, Key>(content: row, action: action) }
        return apply(row)
    }
}
extension TransitionView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { TransitionView<Row>(content: row, transition: transition) }
        return apply(row)
    }
}
extension RefreshableView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { RefreshableView<Row>(content: row, action: action) }
        return apply(row)
    }
}
extension ListStyleView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { ListStyleView<Row, Style>(content: row, style: style) }
        return apply(row)
    }
}
// An accessibility attachment or a modifier of the app's own.
extension ModifiedContent: RowModifier where Content: View {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View {
            let modified: Any = ModifiedContent<Row, Modifier>(content: row, modifier: modifier)
            guard let view = modified as? any View else { preconditionFailure("ModifiedContent of a view is no view") }
            return view
        }
        return apply(row)
    }
}

/// A view of the framework that is one row whatever its body holds.
@MainActor private protocol SingleRow {}
extension Button: SingleRow {}

/// Whether a view is a collection of rows rather than one row.
@MainActor internal func isCollection<V: View>(_ type: V.Type) -> Bool {
    if V.self is any FlattenedSection.Type { return true }
    if V.self is any FlattenedView.Type { return true }
    if let modifier = V.self as? any RowModifier.Type { return isCollection(modifier.rowsType) }
    // A view the engine lays out itself has no body to read.
    if V.self is any SingleRow.Type || V.self is any LayoutView.Type || V.Body.self == Never.self { return false }
    if V.Body.self is AnyView.Type || V.Body.self is any OptionalView.Type { return false }
    return isCollection(V.Body.self)
}

@MainActor private protocol OptionalView {}
extension Optional: OptionalView {}

internal enum LazyRole: Hashable {
    case row, header, footer
}

@MainActor internal struct LazyItem {
    let view: any View
    let node: ViewNode
    let revision: Int
    let ids: [AnyHashable]
    let role: LazyRole
    let section: Int?
}

@MainActor private final class LazyState {
    var cross: CGFloat?
    var reported: CGFloat = 0
    var lengths: [ObjectIdentifier: CGFloat] = [:]
    var widths: [ObjectIdentifier: CGFloat] = [:]
    var gaps: [ObjectIdentifier: CGFloat] = [:]
    var roles: [ObjectIdentifier: LazyRole] = [:]
    /// The length taken for a view that has not been built: the mean of its kind (row, header or footer)
    /// among those the first layout built.
    var units: [LazyRole: CGFloat] = [:]
    var visible: Set<ObjectIdentifier> = []
    var lastVisible: Int?

    func mean(_ role: LazyRole?) -> CGFloat? {
        let known = lengths.filter { role == nil || roles[$0.key] == role }.values
        return known.isEmpty ? nil : known.reduce(0, +) / CGFloat(known.count)
    }
    func estimate(_ role: LazyRole) -> CGFloat { units[role] ?? mean(role) ?? mean(.row) ?? mean(nil) ?? 0 }
}

@MainActor internal struct LazyList {
    var items: [LazyItem] = []
    var sections = 0
    var deferral: GridDeferral?

    mutating func collect(_ view: any View, node: ViewNode, engine: ViewEngine, environment: EnvironmentValues,
                          revision: Int, ids: [AnyHashable], role: LazyRole, section: Int?,
                          modifiers: [any RowModifier] = []) {
        func open<V: View>(_ view: V) {
            if view is EmptyView { return }
            if let part = view as? any FlattenedSection, let parts = part.parts, role == .row {
                node.resetVisits()
                let index = sections
                sections += 1
                let pieces: [(any View, LazyRole)] = [(parts.header, .header), (parts.content, .row), (parts.footer, .footer)]
                for (key, piece) in pieces.enumerated() where !(piece.0 is EmptyView) {
                    collect(piece.0, node: node.child(key), engine: engine, environment: environment,
                            revision: revision, ids: ids, role: piece.1, section: index, modifiers: modifiers)
                }
                return
            }
            // A header or footer of several views is one row.
            if role == .row, view is any FlattenedView, let container = view as? any ContainerView {
                node.resetVisits()
                if deferral?.take(view, into: &self, at: GridSite(node: node, engine: engine, environment: environment, revision: revision, ids: ids, section: section, modifiers: modifiers)) == true { return }
                if node.dirty || node.childViews == nil || node.inputRevision != revision {
                    node.dirty = false
                    node.inputRevision = revision
                    node.bodyRevision = engine.nextRevision()
                    node.childViews = EvaluationContext.deferredOwner.withValue(container.deferredClosureOwner) {
                        EvaluationContext.evaluate(on: node) { container.children(in: node) }
                    }
                }
                let identifies = view is any IdentifyingContainer
                for child in node.childViews! {
                    let childNode = node.child(child.key)
                    if identifies { childNode.scrollIdentifier = child.key }
                    collect(child.view, node: childNode, engine: engine, environment: environment,
                            revision: node.bodyRevision, ids: identifies ? ids + [child.key] : ids,
                            role: role, section: section, modifiers: modifiers)
                }
                return
            }
            if role == .row, let modifier = view as? any RowModifier, isCollection(V.self) {
                node.resetVisits()
                collect(modifier.rows, node: node.child(0), engine: engine,
                        environment: modifier.rowEnvironment(environment), revision: revision, ids: ids,
                        role: role, section: section, modifiers: modifiers + [modifier])
                return
            }
            if role == .row, V.Body.self != Never.self, isCollection(V.self) {
                node.resetVisits()
                engine.evaluateBody(view, node: node, environment: environment, revision: revision)
                collect(node.body!, node: node.child(0), engine: engine, environment: environment,
                        revision: node.bodyRevision, ids: ids, role: role, section: section, modifiers: modifiers)
                return
            }
            var identified = ids
            if let named = view as? any NamedView { identified.append(named.name) }
            var row: any View = view
            for modifier in modifiers.reversed() { row = modifier.modifying(row) }
            items.append(LazyItem(view: row, node: node, revision: revision, ids: identified, role: role, section: section))
        }
        open(view)
    }
}

@MainActor private protocol NamedView {
    var name: AnyHashable { get }
}
extension IdentityView: NamedView {
    var name: AnyHashable { AnyHashable(id) }
}

/// One lazy stack's layout: `axis` is true for a horizontal one.
@MainActor private struct LazyLayout {
    let engine: ViewEngine
    let environment: EnvironmentValues
    let horizontal: Bool
    let fraction: CGFloat
    let spacing: CGFloat?
    let pinned: PinnedScrollableViews
    let list: LazyList
    let state: LazyState

    var items: [LazyItem] { list.items }

    func along(_ size: CGSize) -> CGFloat { horizontal ? size.width : size.height }
    func across(_ size: CGSize) -> CGFloat { horizontal ? size.height : size.width }
    func size(_ along: CGFloat, _ across: CGFloat) -> CGSize {
        horizontal ? CGSize(width: along, height: across) : CGSize(width: across, height: along)
    }

    func build(_ index: Int, appearing: Bool) -> ViewLayout {
        let item = items[index]
        func make() -> ViewLayout {
            EvaluationContext.overlaysContent.withValue(false) {
                stackAxis.$value.withValue(horizontal) {
                    dividerAxis.$value.withValue(horizontal) {
                        engine.build(item.view, node: item.node, environment: environment, revision: item.revision)
                    }
                }
            }
        }
        return appearing ? make() : engine.measuringRows(make)
    }

    /// Builds a row and keeps its length.
    func measure(_ index: Int, appearing: Bool, cross: CGFloat) -> (ViewLayout, CGSize) {
        let layout = build(index, appearing: appearing)
        let measured = layout.count == 0 ? .zero : layout.size(size(.nan, cross))
        let key = ObjectIdentifier(items[index].node)
        state.lengths[key] = along(measured)
        state.widths[key] = across(measured)
        state.roles[key] = items[index].role
        return (layout, measured)
    }

    /// The first two rows are built for the estimate of the rest, seen or not.
    func prepare(cross: CGFloat) {
        for index in items.indices.prefix(2) where state.lengths[ObjectIdentifier(items[index].node)] == nil {
            _ = measure(index, appearing: false, cross: cross)
        }
    }

    func gap(before index: Int) -> CGFloat {
        if let spacing { return spacing }
        return state.gaps[ObjectIdentifier(items[index].node)] ?? 8
    }

    /// The default space between two built rows, as the eager stack places them.
    func defaultGap(_ first: ViewLayout, _ second: ViewLayout, cross: CGFloat) -> CGFloat {
        let offer = size(.nan, cross)
        let pair = stackLayout([first, second], axis: horizontal, spacing: nil, alignment: .center, environment: environment)
        return along(pair.size(offer)) - along(first.size(offer)) - along(second.size(offer))
    }

    /// The places of all the rows from what is known of them.
    func positions() -> (starts: [CGFloat], total: CGFloat) {
        var position: CGFloat = 0
        var starts: [CGFloat] = []
        let estimates = [LazyRole.row, .header, .footer].map { ($0, state.estimate($0)) }
        let estimate = Dictionary(uniqueKeysWithValues: estimates)
        for index in items.indices {
            if index > 0 { position += gap(before: index) }
            starts.append(position)
            position += state.lengths[ObjectIdentifier(items[index].node)] ?? estimate[items[index].role]!
        }
        return (starts, position)
    }

    /// The content's length. While a view is unbuilt it is no shorter than the first view followed by, for
    /// each other view, the mean of the rows among the first two (vertical_alignments, the equal rows).
    func length() -> CGFloat {
        let total = positions().total
        guard items.contains(where: { state.lengths[ObjectIdentifier($0.node)] == nil }),
              let first = state.lengths[ObjectIdentifier(items[0].node)] else { return total }
        let opening = items.prefix(2).filter { $0.role == .row }.compactMap { state.lengths[ObjectIdentifier($0.node)] }
        let row = opening.isEmpty ? state.estimate(.row) : opening.reduce(0, +) / CGFloat(opening.count)
        return max(total, items.indices.dropFirst().reduce(first) { $0 + gap(before: $1) + row })
    }

    /// A vertical stack's height is a whole number of points (Text memo, the lazy stack's spacing).
    func reportedLength() -> CGFloat { horizontal ? length() : (length() - 0.001).rounded(.up) }

    func sizing(_ offer: CGSize) -> CGSize {
        engine.scrollScope?.hasLazyRows = true
        let finite = across(offer).isFinite && across(offer) != .greatestFiniteMagnitude
        let cross = finite ? max(0, across(offer)) : .nan
        prepare(cross: cross)
        let widest = items.compactMap { state.widths[ObjectIdentifier($0.node)] }.max() ?? 0
        state.reported = reportedLength()
        // A vertical stack is no narrower than its widest view (Text memo); a horizontal one answers what it is offered.
        return size(state.reported, !finite ? widest : horizontal ? cross : max(cross, widest))
    }

    func draw(_ rect: CGRect) -> Preferences {
        guard let window = engine.host?.window else { return [:] }
        let scope = engine.scrollScope
        let rendering = !HiddenLayout.active && !engine.isMeasuringListRow
        let visible = scope?.visible ?? window.bounds
        let origin = horizontal ? rect.minX : rect.minY
        let low = (horizontal ? visible.minX : visible.minY) - origin
        let high = (horizontal ? visible.maxX : visible.maxY) - origin
        let shown = visible.width > 0 && visible.height > 0
        let cross = across(rect.size)
        // Measures taken across another length do not hold.
        if state.cross != cross {
            state.lengths = [:]
            state.widths = [:]
            state.units = [:]
            state.cross = cross
        }
        prepare(cross: cross)
        func intersects(_ start: CGFloat, _ length: CGFloat) -> Bool {
            shown && start < high && start + length > low
        }

        // The sections on screen, whose pinned views are on screen with them.
        let estimated = positions()
        var ranges: [Int: (start: CGFloat, end: CGFloat)] = [:]
        for (index, item) in items.enumerated() {
            guard let section = item.section else { continue }
            let start = estimated.starts[index]
            let end = start + (state.lengths[ObjectIdentifier(item.node)] ?? state.estimate(item.role))
            ranges[section] = (min(ranges[section]?.start ?? start, start), max(ranges[section]?.end ?? end, end))
        }
        func isPinned(_ item: LazyItem) -> Bool {
            item.role == .header && pinned.contains(.sectionHeaders) || item.role == .footer && pinned.contains(.sectionFooters)
        }

        // Where each section goes on after its header, which a pinned footer does not pass.
        var bodies: [Int: CGFloat] = [:]
        for (index, item) in items.enumerated() where item.role == .header && index + 1 < items.count {
            bodies[item.section!] = estimated.starts[index + 1]
        }
        var layouts: [Int: ViewLayout] = [:]
        var starts: [CGFloat] = []
        var lengths: [CGFloat] = []
        var appearing: [Int] = []
        var updates: [[() -> Void]] = []
        var position: CGFloat = 0
        let jumping = scope?.jumping == true
        let previous = state.lastVisible
        for (index, item) in items.enumerated() {
            let key = ObjectIdentifier(item.node)
            let known = state.lengths[key] ?? state.estimate(item.role)
            if index > 0 { position += gap(before: index) }
            let sectionShows = item.section.flatMap { ranges[$0] }.map { intersects($0.start, $0.end - $0.start) } ?? false
            var appears = intersects(position, max(known, 0.001)) || isPinned(item) && item.role == .header && sectionShows
            // A pinned footer is on screen where it is put, at the far end of what shows.
            if isPinned(item), item.role == .footer, sectionShows, let section = item.section, let range = ranges[section],
               let end = scope?.pinning.map({ (horizontal ? $0.maxX : $0.maxY) - origin }) {
                appears = intersects(min(position, max(end - known, bodies[section] ?? range.start)), known)
            }
            // Scrolling on builds every row it passes, so that their places are known.
            let passed = shown && !jumping && previous.map { index > $0 } == true && position + known <= low
            var length = known
            if appears || passed {
                let start = engine.updatePosition
                let (layout, measured) = measure(index, appearing: appears && rendering, cross: cross)
                updates.append(engine.takeUpdates(from: start))
                length = along(measured)
                if appears {
                    layouts[index] = layout
                    appearing.append(index)
                }
                if spacing == nil, index > 0, let before = layouts[index - 1] {
                    let space = defaultGap(before, layout, cross: cross)
                    position += space - gap(before: index)
                    state.gaps[key] = space
                }
            }
            starts.append(position)
            lengths.append(length)
            position += length
        }
        for actions in updates.reversed() { engine.appendUpdates(actions) }

        if rendering {
            for role in [LazyRole.row, .header, .footer] where state.units[role] == nil {
                state.units[role] = state.mean(role)
            }
            let now = Set(appearing.map { ObjectIdentifier(items[$0].node) })
            for item in items where state.visible.contains(ObjectIdentifier(item.node)) && !now.contains(ObjectIdentifier(item.node)) {
                item.node.leaveListViewport()
            }
            state.visible = now
            // Outside a scroll view nothing else lays the stack out again with what drawing measured.
            if scope == nil && reportedLength() != state.reported {
                engine.requestLayout(of: horizontal ? "LazyHStack" : "LazyVStack",
                                     because: "its length went from \(state.reported) to \(reportedLength())")
            }
            if let last = appearing.last(where: { !isPinned(items[$0]) }) { state.lastVisible = last }
        }
        // A row that leaves the data is gone with its measure.
        let present = Set(items.map { ObjectIdentifier($0.node) })
        state.lengths = state.lengths.filter { present.contains($0.key) }

        // Pinned views stay within what no inset covers, pushed by their own section's other end: the stack's
        // spacing lies between a pinned view and what pushes it.
        let pinning = scope?.pinning
        let pinLow = pinning.map { (horizontal ? $0.minX : $0.minY) - origin }
        let pinHigh = pinning.map { (horizontal ? $0.maxX : $0.maxY) - origin }
        var placed = starts
        for (index, item) in items.enumerated() where isPinned(item) {
            guard let section = item.section, let pinLow, let pinHigh else { continue }
            let members = items.indices.filter { items[$0].section == section }
            let first = members.first!, last = members.last!
            if item.role == .header {
                let body = items[last].role == .footer ? last - 1 : last
                let end = starts[body] + lengths[body]
                var start = max(starts[index], min(pinLow, end - lengths[index]))
                // A header with no place on screen is put ahead of its section.
                if start != starts[index] && !intersects(start, lengths[index]) { start = starts[first] - lengths[index] }
                placed[index] = start
            } else {
                let body = items[first].role == .header ? first + 1 : first
                placed[index] = min(starts[index], max(pinHigh - lengths[index], starts[body]))
            }
        }

        var preferences: Preferences = [:]
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let fraction = !horizontal && rightToLeft ? 1 - self.fraction : self.fraction
        func frame(_ index: Int) -> CGRect {
            let breadth = state.widths[ObjectIdentifier(items[index].node)] ?? cross
            let inset = (cross - breadth) * fraction
            return horizontal
                ? CGRect(x: origin + placed[index], y: rect.minY + inset, width: lengths[index], height: breadth)
                : CGRect(x: rect.minX + inset, y: origin + placed[index], width: breadth, height: lengths[index])
        }
        // ScrollContainers memo, S20.
        let headerWidths = items.filter { $0.role == .header }.compactMap { state.widths[ObjectIdentifier($0.node)] }
        let widePinned = !horizontal && pinned.contains(.sectionHeaders)
            && !headerWidths.isEmpty && headerWidths.allSatisfy { $0 == cross }
        for (index, item) in items.enumerated() {
            for id in item.ids {
                scope?.targets.append((ScrollTag(node: ObjectIdentifier(item.node), id: id,
                                                 underWidePinnedHeaders: widePinned && item.section != nil), frame(index)))
            }
        }
        // Pinned views are drawn over the rows.
        let order = appearing.filter { !isPinned(items[$0]) } + appearing.filter { isPinned(items[$0]) }
        let firstRegion = engine.tapRegions.count
        for index in order {
            guard let layout = layouts[index], layout.count > 0 else { continue }
            let target = frame(index)
            let before = engine.tapRegions.count
            merge(&preferences, layout.render(in: target, proposal: size(.nan, cross)))
            // What is drawn over the rows takes the tap first.
            if isPinned(items[index]) {
                let regions = Array(engine.tapRegions[before...])
                engine.tapRegions.removeSubrange(before...)
                engine.tapRegions.insert(contentsOf: regions, at: firstRegion)
            }
        }
        return preferences
    }
}

@MainActor private func lazyLayout<Content: View>(_ content: Content, horizontal: Bool, fraction: CGFloat, spacing: CGFloat?,
                                                  pinned: PinnedScrollableViews, engine: ViewEngine, node: ViewNode,
                                                  environment: EnvironmentValues, revision: Int) -> ViewLayout {
    let state = node.updateValue as? LazyState ?? LazyState()
    node.updateValue = state
    var list = LazyList()
    list.collect(content, node: node.child(0), engine: engine, environment: environment, revision: revision,
                 ids: [], role: .row, section: nil)
    let layout = LazyLayout(engine: engine, environment: environment, horizontal: horizontal, fraction: fraction,
                            spacing: spacing.map { $0.isFinite ? $0 : 0 }, pinned: pinned, list: list, state: state)
    return ViewLayout(count: 1, sizing: { layout.sizing($0) }, draw: { rect, _ in layout.draw(rect) })
}

extension LazyVStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        lazyLayout(content, horizontal: false, fraction: alignment.fraction, spacing: spacing, pinned: pinned,
                   engine: engine, node: node, environment: environment, revision: revision)
    }
}

extension LazyHStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if alignment.baseline != .unaligned { NashiRuntime.nashiUnimplemented("LazyHStack.init(alignment: .firstTextBaseline)") }
        return lazyLayout(content, horizontal: true, fraction: alignment.fraction, spacing: spacing, pinned: pinned,
                          engine: engine, node: node, environment: environment, revision: revision)
    }
}
