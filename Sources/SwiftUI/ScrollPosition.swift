// SPDX-License-Identifier: Apache-2.0
// Scroll positions, anchors, geometry, phases, target behaviors and keyboard dismissal.
// See docs/spec/SwiftUI/ScrollPosition.md.

import Foundation
import CoreGraphics
import UIKit
import Synchronization
internal import NashiRuntime

private let positionSerial = Atomic<Int>(0)

/// An identity a position holds.
internal struct ScrollID: Equatable, Sendable {
    let base: any Hashable & Sendable
    var erased: AnyHashable { AnyHashable(base) }
    init(base: any Hashable & Sendable) { self.base = base }
    /// The identity of a view, which the framework does not require to be Sendable. `Sendable` marks
    /// a type and adds nothing to its layout.
    init(erased: AnyHashable) {
        base = unsafeBitCast(erased.base as! any Hashable, to: (any Hashable & Sendable).self)
    }
    static func == (lhs: ScrollID, rhs: ScrollID) -> Bool { lhs.erased == rhs.erased }
}

// MARK: - ScrollPosition

public struct ScrollPosition: Equatable, Sendable {
    internal enum Place: Equatable, Sendable {
        case nowhere
        case edge(Edge)
        case point(CGPoint)
        case x(CGFloat)
        case y(CGFloat)
        case view(ScrollID, UnitPoint?)
        /// Put there by the user, with the view now reported.
        case user(ScrollID?)
    }

    internal var idType: ObjectIdentifier
    internal private(set) var place: Place
    /// Zero for a position as made; each change to it has a number of its own (position_equality_pairs).
    private var serial = 0

    internal init(type: ObjectIdentifier, place: Place) {
        idType = type
        self.place = place
    }

    private mutating func move(to place: Place) {
        self.place = place
        serial = positionSerial.wrappingAdd(1, ordering: .relaxed).newValue
    }

    internal mutating func report(_ id: ScrollID?) { move(to: .user(id)) }

    public init(id: some Hashable & Sendable, anchor: UnitPoint? = nil) {
        self.init(type: ObjectIdentifier(Swift.type(of: id)), place: .view(ScrollID(base: id), anchor))
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self) {
        self.init(type: ObjectIdentifier(idType), place: .nowhere)
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, edge: Edge) {
        self.init(type: ObjectIdentifier(idType), place: .edge(edge))
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, point: CGPoint) {
        self.init(type: ObjectIdentifier(idType), place: .point(point))
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, x: CGFloat) {
        self.init(type: ObjectIdentifier(idType), place: .x(x))
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, x: CGFloat, y: CGFloat) {
        self.init(type: ObjectIdentifier(idType), place: .point(CGPoint(x: x, y: y)))
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, y: CGFloat) {
        self.init(type: ObjectIdentifier(idType), place: .y(y))
    }

    public var edge: Edge? {
        if case .edge(let edge) = place { return edge }
        return nil
    }
    public var isPositionedByUser: Bool {
        get {
            if case .user = place { return true }
            return false
        }
        // Writing false gives nothing back (position_positioned_by_user_writes).
        set { if newValue { move(to: .user(nil)) } }
    }
    public var point: CGPoint? {
        if case .point(let point) = place { return point }
        return nil
    }
    public var viewID: (any Hashable & Sendable)? {
        switch place {
        case .view(let id, _): id.base
        case .user(let id): id?.base
        default: nil
        }
    }
    public var x: CGFloat? {
        if case .x(let x) = place { return x }
        return nil
    }
    public var y: CGFloat? {
        if case .y(let y) = place { return y }
        return nil
    }

    public mutating func scrollTo(edge: Edge) { move(to: .edge(edge)) }
    public mutating func scrollTo(id: some Hashable & Sendable, anchor: UnitPoint? = nil) {
        move(to: .view(ScrollID(base: id), anchor))
    }
    public mutating func scrollTo(point: CGPoint) { move(to: .point(point)) }
    public mutating func scrollTo(x: CGFloat) { move(to: .x(x)) }
    public mutating func scrollTo(x: CGFloat, y: CGFloat) { move(to: .point(CGPoint(x: x, y: y))) }
    public mutating func scrollTo(y: CGFloat) { move(to: .y(y)) }

    public func viewID<T>(type: T.Type) -> T? where T: Hashable, T: Sendable { viewID as? T }
}

// MARK: - Anchor roles

public struct ScrollAnchorRole: Hashable, Sendable {
    internal let role: Int
    public static var alignment: ScrollAnchorRole { ScrollAnchorRole(role: 0) }
    public static var initialOffset: ScrollAnchorRole { ScrollAnchorRole(role: 1) }
    public static var sizeChanges: ScrollAnchorRole { ScrollAnchorRole(role: 2) }
}

// MARK: - Geometry and phases

public struct ScrollGeometry: Equatable, Sendable, CustomDebugStringConvertible {
    public var contentOffset: CGPoint
    public var contentSize: CGSize
    public var contentInsets: EdgeInsets
    public var containerSize: CGSize
    /// What the visible rectangle is longer than the container by: the insets of a system's geometry.
    private var outset = CGSize.zero

    public init(contentOffset: CGPoint, contentSize: CGSize, contentInsets: EdgeInsets, containerSize: CGSize) {
        self.contentOffset = contentOffset
        self.contentSize = contentSize
        self.contentInsets = contentInsets
        self.containerSize = containerSize
    }
    internal init(offset: CGPoint, content: CGSize, insets: UIEdgeInsets, container: CGSize, bounds: CGSize) {
        self.init(contentOffset: offset, contentSize: content,
                  contentInsets: EdgeInsets(top: insets.top, leading: insets.left, bottom: insets.bottom,
                                            trailing: insets.right), containerSize: container)
        outset = CGSize(width: bounds.width - container.width, height: bounds.height - container.height)
    }
    public var bounds: CGRect { CGRect(origin: contentOffset, size: containerSize) }
    public var visibleRect: CGRect {
        CGRect(x: contentOffset.x, y: contentOffset.y, width: containerSize.width + outset.width,
               height: containerSize.height + outset.height)
    }
    public var debugDescription: String {
        let insets = contentInsets, visible = visibleRect
        return "<ScrollGeometry: contentOffset (\(contentOffset.x), \(contentOffset.y)), "
            + "contentSize (\(contentSize.width), \(contentSize.height)), contentInsets <top: \(insets.top), "
            + "leading: \(insets.leading), bottom: \(insets.bottom), trailing: \(insets.trailing)>, "
            + "containerSize (\(containerSize.width), \(containerSize.height)), "
            + "visibleRect (\(visible.minX), \(visible.minY), \(visible.width), \(visible.height))>"
    }
}

@frozen public enum ScrollPhase: BitwiseCopyable, Hashable, Sendable, CustomDebugStringConvertible {
    case idle
    case tracking
    case interacting
    case decelerating
    case animating

    public var isScrolling: Bool { self != .idle }
    public var debugDescription: String {
        switch self {
        case .idle: "idle"
        case .tracking: "tracking"
        case .interacting: "interacting"
        case .decelerating: "decelerating"
        case .animating: "animating"
        }
    }
}

public struct ScrollPhaseChangeContext {
    public let geometry: ScrollGeometry
    public let velocity: CGVector?
}

// MARK: - Target behaviors

public struct ScrollTarget: Hashable {
    public var rect: CGRect
    public var anchor: UnitPoint?
    public static func == (lhs: ScrollTarget, rhs: ScrollTarget) -> Bool {
        lhs.rect == rhs.rect && lhs.anchor == rhs.anchor
    }
    public func hash(into hasher: inout Hasher) {
        for value in [rect.origin.x, rect.origin.y, rect.width, rect.height] { hasher.combine(value) }
        hasher.combine(anchor)
    }
}

@dynamicMemberLookup public struct ScrollTargetBehaviorContext {
    public let originalTarget: ScrollTarget
    public let velocity: CGVector
    public let contentSize: CGSize
    public let containerSize: CGSize
    public let axes: Axis.Set
    internal let environment: EnvironmentValues
    /// The frames of the target layout's views, in the content.
    internal let views: [CGRect]
    public subscript<T>(dynamicMember keyPath: KeyPath<EnvironmentValues, T>) -> T {
        environment[keyPath: keyPath]
    }
}

public protocol ScrollTargetBehavior {
    typealias TargetContext = ScrollTargetBehaviorContext
    func updateTarget(_ target: inout ScrollTarget, context: Self.TargetContext)
}

/// A behavior of this framework, which a change of size asks nothing that a picture shows.
internal protocol SystemScrollBehavior {}

public struct PagingScrollTargetBehavior: ScrollTargetBehavior, SystemScrollBehavior {
    public init() {}
    public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        func page(_ value: CGFloat, _ length: CGFloat) -> CGFloat {
            length > 0 ? (value / length).rounded() * length : value
        }
        if context.axes.contains(.horizontal) {
            target.rect.origin.x = page(target.rect.origin.x, context.containerSize.width)
        }
        if context.axes.contains(.vertical) {
            target.rect.origin.y = page(target.rect.origin.y, context.containerSize.height)
        }
    }
}

public struct ViewAlignedScrollTargetBehavior: ScrollTargetBehavior, SystemScrollBehavior {
    public struct LimitBehavior {
        private let limit: Int
        public static var automatic: LimitBehavior { LimitBehavior(limit: 0) }
        public static var always: LimitBehavior { LimitBehavior(limit: 1) }
        public static var alwaysByFew: LimitBehavior { LimitBehavior(limit: 2) }
        public static var alwaysByOne: LimitBehavior { LimitBehavior(limit: 3) }
        public static var never: LimitBehavior { LimitBehavior(limit: 4) }
    }

    // A limit bounds the views a gesture passes, and a target here carries no speed to pass any with.
    private let anchor: UnitPoint?

    public init(limitBehavior: LimitBehavior = .automatic) { anchor = nil }
    public init(anchor: UnitPoint?) { self.anchor = anchor }
    public init(limitBehavior: LimitBehavior, anchor: UnitPoint?) { self.anchor = anchor }
    public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let anchor = anchor ?? .topLeading
        func aligned(_ value: CGFloat, _ container: CGFloat, _ content: CGFloat,
                     _ frames: [(CGFloat, CGFloat)], _ part: CGFloat) -> CGFloat {
            // The end of the content stays.
            if container > 0 && value >= content - container - 0.5 { return value }
            let places = frames.map { $0.0 + part * $0.1 - part * container }
            return places.min { abs($0 - value) < abs($1 - value) } ?? value
        }
        if context.axes.contains(.horizontal) {
            target.rect.origin.x = aligned(target.rect.origin.x, context.containerSize.width, context.contentSize.width,
                                           context.views.map { ($0.minX, $0.width) }, anchor.x)
        }
        if context.axes.contains(.vertical) {
            target.rect.origin.y = aligned(target.rect.origin.y, context.containerSize.height, context.contentSize.height,
                                           context.views.map { ($0.minY, $0.height) }, anchor.y)
        }
    }
}

public extension ScrollTargetBehavior where Self == PagingScrollTargetBehavior {
    static var paging: PagingScrollTargetBehavior { PagingScrollTargetBehavior() }
}

public extension ScrollTargetBehavior where Self == ViewAlignedScrollTargetBehavior {
    static var viewAligned: ViewAlignedScrollTargetBehavior { ViewAlignedScrollTargetBehavior() }
    static func viewAligned(limitBehavior: ViewAlignedScrollTargetBehavior.LimitBehavior) -> Self {
        ViewAlignedScrollTargetBehavior(limitBehavior: limitBehavior)
    }
    static func viewAligned(anchor: UnitPoint?) -> Self { ViewAlignedScrollTargetBehavior(anchor: anchor) }
    static func viewAligned(limitBehavior: ViewAlignedScrollTargetBehavior.LimitBehavior,
                            anchor: UnitPoint?) -> Self {
        ViewAlignedScrollTargetBehavior(limitBehavior: limitBehavior, anchor: anchor)
    }
}

// MARK: - Keyboard dismissal

public struct ScrollDismissesKeyboardMode: Hashable, Sendable {
    internal let mode: Int
    public static var automatic: ScrollDismissesKeyboardMode { ScrollDismissesKeyboardMode(mode: 0) }
    public static var immediately: ScrollDismissesKeyboardMode { ScrollDismissesKeyboardMode(mode: 1) }
    public static var interactively: ScrollDismissesKeyboardMode { ScrollDismissesKeyboardMode(mode: 2) }
    public static var never: ScrollDismissesKeyboardMode { ScrollDismissesKeyboardMode(mode: 3) }
}

// MARK: - Settings

/// The id binding, erased.
internal struct ScrollIDBinding {
    let get: () -> ScrollID?
    let set: (ScrollID?) -> Void
}

internal struct ScrollSettings: EnvironmentKey, @unchecked Sendable {
    static var defaultValue: ScrollSettings { ScrollSettings() }
    var position: Binding<ScrollPosition>?
    var ids: ScrollIDBinding?
    var boundAnchor: UnitPoint?
    var anchor: UnitPoint?
    var roleAnchors: [Int: UnitPoint] = [:]
    var behavior: (any ScrollTargetBehavior)?
    var keyboard = ScrollDismissesKeyboardMode.automatic

    func anchor(for role: ScrollAnchorRole) -> UnitPoint? { roleAnchors[role.role] ?? anchor }

    /// What the content of the scroll view that took the binding sees.
    mutating func release() {
        position = nil
        ids = nil
        boundAnchor = nil
    }
}

extension EnvironmentValues {
    internal var scrollSettings: ScrollSettings {
        get { self[ScrollSettings.self] }
        set { self[ScrollSettings.self] = newValue }
    }
}

// MARK: - Modifiers

public extension View {
    nonisolated func scrollPosition(_ position: Binding<ScrollPosition>, anchor: UnitPoint? = nil) -> some View {
        return transformEnvironment(\.scrollSettings) {
            $0.position = position
            $0.ids = nil
            $0.boundAnchor = anchor
        }
    }
    nonisolated func scrollPosition(id: Binding<(some Hashable)?>, anchor: UnitPoint? = nil) -> some View {
        nonisolated(unsafe) let ids = ScrollIDBinding(id: id)
        return transformEnvironment(\.scrollSettings) {
            $0.ids = ids
            $0.position = nil
            $0.boundAnchor = anchor
        }
    }
    nonisolated func defaultScrollAnchor(_ anchor: UnitPoint?) -> some View {
        transformEnvironment(\.scrollSettings) { if let anchor { $0.anchor = anchor } }
    }
    nonisolated func defaultScrollAnchor(_ anchor: UnitPoint?, for role: ScrollAnchorRole) -> some View {
        transformEnvironment(\.scrollSettings) { if let anchor { $0.roleAnchors[role.role] = anchor } }
    }
    nonisolated func onScrollGeometryChange<T>(for type: T.Type, of transform: @escaping (ScrollGeometry) -> T,
                                               action: @escaping (T, T) -> Void) -> some View where T: Equatable {
        nonisolated(unsafe) let transform = transform, action = action
        return ScrollObserverView(content: self) { GeometryObserver(transform: transform, action: action) }
    }
    nonisolated func onScrollPhaseChange(_ action: @escaping (ScrollPhase, ScrollPhase) -> Void) -> some View {
        nonisolated(unsafe) let action = action
        return ScrollObserverView(content: self) { PhaseObserver { old, new, _ in action(old, new) } }
    }
    nonisolated func onScrollPhaseChange(
        _ action: @escaping (ScrollPhase, ScrollPhase, ScrollPhaseChangeContext) -> Void) -> some View {
        nonisolated(unsafe) let action = action
        return ScrollObserverView(content: self) { PhaseObserver(action: action) }
    }
    nonisolated func scrollTargetBehavior(_ behavior: some ScrollTargetBehavior) -> some View {
        nonisolated(unsafe) let behavior = behavior
        return transformEnvironment(\.scrollSettings) { $0.behavior = behavior }
    }
    nonisolated func scrollTargetLayout(isEnabled: Bool = true) -> some View {
        ScrollTargetLayoutView(content: self, isEnabled: isEnabled)
    }
    nonisolated func scrollDismissesKeyboard(_ mode: ScrollDismissesKeyboardMode) -> some View {
        transformEnvironment(\.scrollSettings) { $0.keyboard = mode }
    }
}

extension ScrollIDBinding {
    init<ID: Hashable>(id binding: Binding<ID?>) {
        nonisolated(unsafe) let binding = binding
        get = { binding.wrappedValue.map { ScrollID(erased: AnyHashable($0)) } }
        set = { binding.wrappedValue = $0?.erased.base as? ID }
    }
}

// MARK: - The target layout

private nonisolated struct ScrollTargetLayoutView<Content: View>: View, LayoutView {
    let content: Content
    let isEnabled: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let layout = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        return layout.drawn { draw in
            guard isEnabled, let scope = engine.scrollScope else { return draw() }
            let start = scope.targets.count
            let preferences = draw()
            for index in scope.targets.indices.dropFirst(start) { scope.targets[index].tag.inLayout = true }
            return preferences
        }
    }
}

private extension ViewLayout {
    /// The layout and each of its members drawn through `around`.
    func drawn(_ around: @escaping @MainActor (@MainActor () -> Preferences) -> Preferences) -> ViewLayout {
        func wrapped(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            let draw = layout.draw
            result.draw = { rect, proposal in around { draw(rect, proposal) } }
            return result
        }
        var result = wrapped(self)
        result.members = members.map { $0.map(wrapped) }
        return result
    }
}

// MARK: - Observers

@MainActor private protocol ScrollObserving: AnyObject {
    func observe(_ scroll: UIScrollView, engine: ViewEngine)
}

/// A modifier that reports on the first scroll view drawn inside its content.
private nonisolated struct ScrollObserverView<Content: View>: View, LayoutView {
    let content: Content
    let make: @MainActor () -> any ScrollObserving
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let made = make()
        let observer: any ScrollObserving
        if let kept = node.updateValue as? any ScrollObserving, type(of: kept) == type(of: made) {
            (kept as? any ScrollRefreshing)?.refresh(from: made)
            observer = kept
        } else {
            observer = made
            node.updateValue = made
        }
        let layout = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        return layout.drawn { draw in
            let start = engine.listContainers.count
            let preferences = draw()
            if !HiddenLayout.active && !engine.isMeasuringListRow,
               // A list's scroll view stands in a view of its own.
               let scroll = engine.listContainers.dropFirst(start).lazy
                .compactMap({ $0 as? UIScrollView ?? $0.subviews.lazy.compactMap({ $0 as? UIScrollView }).first }).first {
                observer.observe(scroll, engine: engine)
            }
            return preferences
        }
    }
}

/// An observer that takes the closures of the latest evaluation and keeps what it has seen.
@MainActor private protocol ScrollRefreshing {
    func refresh(from other: any ScrollObserving)
}

/// What a scroll view reports of itself. A list's container is the whole of its bounds
/// (geometry_of_list).
@MainActor private func scrollGeometry(of scroll: UIScrollView, offset: CGPoint? = nil) -> ScrollGeometry {
    let insets = scroll.adjustedContentInset, size = scroll.bounds.size
    let container = scroll is ScrollViewContainer
        ? CGSize(width: size.width - insets.left - insets.right, height: size.height - insets.top - insets.bottom)
        : size
    return ScrollGeometry(offset: offset ?? scroll.contentOffset, content: scroll.contentSize, insets: insets,
                          container: container, bounds: size)
}

/// The geometry before the insets have moved the content: what an observer is first told of.
@MainActor private func initialGeometry(of scroll: UIScrollView) -> ScrollGeometry {
    if scroll is ScrollViewContainer { return scrollGeometry(of: scroll, offset: .zero) }
    return ScrollGeometry(contentOffset: .zero, contentSize: .zero, contentInsets: EdgeInsets(), containerSize: .zero)
}

@MainActor private final class GeometryObserver<Value: Equatable>: ScrollObserving, ScrollRefreshing {
    private var transform: (ScrollGeometry) -> Value
    private var action: (Value, Value) -> Void
    private var geometry: ScrollGeometry?
    private var value: Value?

    init(transform: @escaping (ScrollGeometry) -> Value, action: @escaping (Value, Value) -> Void) {
        self.transform = transform
        self.action = action
    }

    func refresh(from other: any ScrollObserving) {
        guard let other = other as? GeometryObserver<Value> else { return }
        transform = other.transform
        action = other.action
    }

    func observe(_ scroll: UIScrollView, engine: ViewEngine) {
        let now = scrollGeometry(of: scroll)
        guard now != geometry else { return }
        let first = geometry == nil ? initialGeometry(of: scroll) : nil
        geometry = now
        // A change is told before the rows it shows appear; the first geometry after the appearances.
        let deliver = first == nil ? engine.enqueuePreference : engine.enqueueDelivery
        deliver { [self] in
            if let first {
                let start = transform(first)
                value = start
                action(start, start)
                if first == now { return }
            }
            let next = transform(now)
            guard let old = value, old != next else { return }
            value = next
            action(old, next)
        }
    }
}

/// The phase of one scroll view and those told of it.
@MainActor private final class ScrollPhases {
    var phase = ScrollPhase.idle
    var observers: [ObjectIdentifier: PhaseObserver] = [:]
    var timer: Timer?

    static func of(_ scroll: UIScrollView) -> ScrollPhases {
        if let phases = scroll.scrollPhases as? ScrollPhases { return phases }
        let phases = ScrollPhases()
        scroll.scrollPhases = phases
        return phases
    }

    /// Moves to `next`, telling of the geometry at `offset`. A change made while a picture is drawn is
    /// told after it.
    func move(to next: ScrollPhase, of scroll: UIScrollView, engine: ViewEngine?, offset: CGPoint? = nil) {
        guard next != phase else { return }
        let old = phase
        phase = next
        let context = ScrollPhaseChangeContext(geometry: scrollGeometry(of: scroll, offset: offset), velocity: .zero)
        for observer in observers.values {
            let tell = { @MainActor in observer.action(old, next, context) }
            if let engine, engine.isRendering { engine.enqueueDelivery { MainActor.assumeIsolated { tell() } } }
            else { tell() }
        }
    }

    /// A programmatic scroll that takes `duration`. The content is at its end from the start.
    func animate(_ scroll: UIScrollView, engine: ViewEngine?, from start: CGPoint, duration: TimeInterval) {
        move(to: .animating, of: scroll, engine: engine, offset: start)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self, weak scroll, weak engine] _ in
            MainActor.assumeIsolated {
                guard let self, let scroll else { return }
                self.move(to: .idle, of: scroll, engine: engine)
            }
        }
    }
}

@MainActor private final class PhaseObserver: ScrollObserving, ScrollRefreshing {
    var action: (ScrollPhase, ScrollPhase, ScrollPhaseChangeContext) -> Void
    private var appeared = false

    init(action: @escaping (ScrollPhase, ScrollPhase, ScrollPhaseChangeContext) -> Void) { self.action = action }

    func refresh(from other: any ScrollObserving) {
        if let other = other as? PhaseObserver { action = other.action }
    }

    func observe(_ scroll: UIScrollView, engine: ViewEngine) {
        ScrollPhases.of(scroll).observers[ObjectIdentifier(self)] = self
        guard !appeared else { return }
        appeared = true
        let context = ScrollPhaseChangeContext(geometry: initialGeometry(of: scroll), velocity: .zero)
        engine.enqueueDelivery { [self] in action(.idle, .idle, context) }
    }
}

/// What a finger does to the phases of any scroll view and to the keyboard (memo N2 and N5).
@MainActor private func dragged(_ finger: NashiScrollFinger, over scroll: UIScrollView, engine: ViewEngine?,
                                keyboard: ScrollDismissesKeyboardMode) {
    let phases = ScrollPhases.of(scroll)
    switch finger {
    case .down:
        phases.timer?.invalidate()
        // ScrollPosition memo, N2: a finger at rest says nothing; one that stops an animated scroll tracks it.
        if phases.phase != .idle { phases.move(to: .tracking, of: scroll, engine: engine) }
    case .scrolling:
        phases.move(to: .interacting, of: scroll, engine: engine)
        if keyboard == .automatic || keyboard == .immediately { _ = scroll.window?.endEditing(true) }
    case .moved(let point):
        if keyboard == .interactively, let window = scroll.window, let engine, let host = engine.host {
            let covered = engine.safeArea(of: host).keyboard
            if covered > 0 && point.y >= window.bounds.height - covered { _ = window.endEditing(true) }
        }
    case .lifted:
        phases.move(to: .idle, of: scroll, engine: engine)
    }
}

/// A list reports phases and dismisses the keyboard; what else moves a scroll view does not move it yet.
@MainActor internal func scrollingList(_ list: UIScrollView, engine: ViewEngine, environment: EnvironmentValues) {
    let settings = environment.scrollSettings
    if settings.position != nil || settings.ids != nil { nashiUnimplemented("View.scrollPosition(_:anchor:) on a List") }
    if settings.anchor != nil || !settings.roleAnchors.isEmpty { nashiUnimplemented("View.defaultScrollAnchor(_:) on a List") }
    if settings.behavior != nil { nashiUnimplemented("View.scrollTargetBehavior(_:) on a List") }
    let keyboard = settings.keyboard
    list.fingerChanged = { [weak list, weak engine] finger in
        if let list { dragged(finger, over: list, engine: engine, keyboard: keyboard) }
    }
}

/// The time an animated scroll takes: the animation's own, or else the default one's.
private func scrollDuration(_ animation: Animation?) -> TimeInterval {
    if case .bezier(_, _, _, _, let duration) = animation?.curve, duration.isFinite, duration > 0 { return duration }
    return 0.35
}

// MARK: - Where a program puts the content

/// The numbers one pass of a scroll view places its content by.
internal struct ScrollPass {
    var viewport: CGSize
    var content: CGSize
    var insets: UIEdgeInsets
    var axes: Axis.Set

    /// The part of the viewport no inset covers.
    var region: CGSize {
        CGSize(width: viewport.width - insets.left - insets.right, height: viewport.height - insets.top - insets.bottom)
    }
    var rest: CGPoint { CGPoint(x: -insets.left, y: -insets.top) }

    private func limit(_ value: CGFloat, _ length: CGFloat, _ total: CGFloat, _ lead: CGFloat, _ trail: CGFloat) -> CGFloat {
        guard value.isFinite else { return -lead }
        return min(max(value, -lead), max(-lead, total - length + trail))
    }

    /// `point` kept within the content; an axis the view does not scroll along rests.
    func clamped(_ point: CGPoint) -> CGPoint {
        CGPoint(x: axes.contains(.horizontal) ? limit(point.x, viewport.width, content.width, insets.left, insets.right) : rest.x,
                y: axes.contains(.vertical) ? limit(point.y, viewport.height, content.height, insets.top, insets.bottom) : rest.y)
    }

    /// The offset an anchor puts content at: within the region when the content is shorter.
    func anchored(_ anchor: UnitPoint) -> CGPoint {
        // An anchor that is no number anchors nothing.
        let x = -insets.left + anchor.x * (content.width - region.width)
        let y = -insets.top + anchor.y * (content.height - region.height)
        return CGPoint(x: axes.contains(.horizontal) && x.isFinite ? x : rest.x,
                       y: axes.contains(.vertical) && y.isFinite ? y : rest.y)
    }

    func isShort(_ axis: Axis.Set) -> Bool {
        axis == .horizontal ? content.width < region.width : content.height < region.height
    }

    func isAt(_ edge: Edge) -> CGPoint {
        let end = clamped(CGPoint(x: CGFloat.greatestFiniteMagnitude, y: CGFloat.greatestFiniteMagnitude))
        switch edge {
        case .top, .leading: return rest
        case .bottom: return CGPoint(x: rest.x, y: end.y)
        case .trailing: return CGPoint(x: end.x, y: rest.y)
        }
    }
}

/// Where a scroll view's content is asked to go, resolved against what a layout shows.
internal struct ScrollRequest {
    enum Kind {
        case view(AnyHashable, UnitPoint?)
        /// A view that a reader asks for.
        case read(AnyHashable, UnitPoint?)
        case offset(CGPoint)
        case edge(Edge)
        /// The rows that showed stay where they were: `shown` are the targets of the last picture, of which
        /// `first` was the first on screen.
        case keep(shown: [(tag: ScrollTag, rect: CGRect)], first: Int, from: CGPoint)
        /// An edge or a coordinate applied once more, should the rows not be those of `shown`.
        case again(ScrollPosition.Place, shown: [(tag: ScrollTag, rect: CGRect)])
    }
    var kind: Kind
    var behavior: (any ScrollTargetBehavior)?
    var environment = EnvironmentValues()
    var animation: Animation?

    var keepsPlace: Bool {
        switch kind {
        case .keep, .again: true
        default: false
        }
    }

    /// The offset asked for, from `start`; nil when the view asked for is not there.
    @MainActor func offset(from start: CGPoint, targets: [(tag: ScrollTag, rect: CGRect)],
                           pass: ScrollPass) -> CGPoint? {
        var result: CGPoint
        switch kind {
        case .offset(let point):
            result = point
        case .edge(let edge):
            result = pass.isAt(edge)
        case .keep(let shown, let first, let old):
            guard let moved = keptMove(shown: shown, first: first, targets: targets) else { return start }
            return pass.clamped(CGPoint(x: old.x + moved.width, y: old.y + moved.height))
        case .again(let place, let shown):
            guard identities(shown) != identities(targets) else { return start }
            switch place {
            case .edge(let edge): return pass.isAt(edge)
            // A coordinate is now taken as the offset itself, without the inset
            // (lazy_point_position_after_appending_rows, lazy_y_position_after_appending_rows).
            case .point(let point): return pass.clamped(point)
            case .x(let x): return CGPoint(x: pass.clamped(CGPoint(x: x, y: start.y)).x, y: start.y)
            case .y(let y): return CGPoint(x: start.x, y: pass.clamped(CGPoint(x: start.x, y: y)).y)
            case .nowhere, .view, .user: return start
            }
        case .view(let id, let anchor), .read(let id, let anchor):
            var covering = false
            if case .view = kind { covering = true }
            // A position means the first of an element's views (id_binding_implicit_and_several_views), a
            // reader all of them together.
            guard let target = covering ? targets.first(where: { $0.tag.id == id })?.rect
                    : scrollTargetFrame(of: id, in: targets) else { return nil }
            result = CGPoint(
                x: !pass.axes.contains(.horizontal) ? start.x : scrolledOffset(start.x, start: target.minX,
                    extent: target.width, anchor: anchor?.x, length: pass.viewport.width, content: pass.content.width,
                    lead: pass.insets.left, trail: pass.insets.right, covering: covering),
                y: !pass.axes.contains(.vertical) ? start.y : scrolledOffset(start.y, start: target.minY,
                    extent: target.height, anchor: anchor?.y, length: pass.viewport.height, content: pass.content.height,
                    lead: pass.insets.top, trail: pass.insets.bottom, covering: covering))
        }
        guard let behavior else { return result }
        return pass.clamped(scrollSettled(result, by: behavior, pass: pass, targets: targets,
                                          environment: environment))
    }
}

/// The identities a picture's targets hold, which a row that is built adds none to.
private func identities(_ targets: some Sequence<(tag: ScrollTag, rect: CGRect)>) -> Set<AnyHashable> {
    Set(targets.map(\.tag.id))
}

/// A row as one picture and the next tell it: views may share an identity, so its node is told apart too.
private struct RowKey: Hashable {
    let node: ObjectIdentifier
    let id: AnyHashable
    init(_ tag: ScrollTag) { (node, id) = (tag.node, tag.id) }
}

/// How far the first row that showed, and is still there, has moved, when rows came or went before it;
/// nil when none did (lazy_rows_inserted_before_with_one_height, lazy_rows_removed_before_with_one_height).
private func keptMove(shown: [(tag: ScrollTag, rect: CGRect)], first: Int,
                      targets: [(tag: ScrollTag, rect: CGRect)]) -> CGSize? {
    let old = shown.map { RowKey($0.tag) }, new = targets.map { RowKey($0.tag) }
    guard identities(shown) != identities(targets) else { return nil }
    let places = Dictionary(new.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
    for index in old.indices.dropFirst(first) {
        guard let place = places[old[index]] else { continue }
        guard identities(shown[..<index]) != identities(targets[..<place]) else { break }
        return CGSize(width: targets[place].rect.minX - shown[index].rect.minX,
                      height: targets[place].rect.minY - shown[index].rect.minY)
    }
    return nil
}

/// The frames of the views no other identified view holds: a target layout's own.
@MainActor private func outermost(_ targets: [(tag: ScrollTag, rect: CGRect)]) -> [(tag: ScrollTag, rect: CGRect)] {
    // In the order their frames start, only those not yet passed can hold the next.
    let ordered = targets.sorted {
        ($0.rect.minY, $0.rect.minX, -$0.rect.height, -$0.rect.width)
            < ($1.rect.minY, $1.rect.minX, -$1.rect.height, -$1.rect.width)
    }
    var open: [CGRect] = []
    return ordered.filter { target in
        open.removeAll { $0.maxY < target.rect.minY }
        guard !open.contains(where: { $0 != target.rect && $0.contains(target.rect) }) else { return false }
        open.append(target.rect)
        return true
    }
}

/// The offset `behavior` makes of `offset`, which it sees as the target of a scroll.
@MainActor private func scrollSettled(_ offset: CGPoint, by behavior: any ScrollTargetBehavior, pass: ScrollPass,
                                      targets: [(tag: ScrollTag, rect: CGRect)],
                                      environment: EnvironmentValues, anchor: UnitPoint? = .topLeading) -> CGPoint {
    let origin = CGPoint(x: offset.x + pass.insets.left, y: offset.y + pass.insets.top)
    var target = ScrollTarget(rect: CGRect(origin: origin, size: pass.region), anchor: anchor)
    let context = ScrollTargetBehaviorContext(originalTarget: target, velocity: .zero, contentSize: pass.content,
                                              containerSize: pass.region, axes: pass.axes, environment: environment,
                                              views: outermost(targets.filter(\.tag.inLayout)).map(\.rect))
    behavior.updateTarget(&target, context: context)
    guard target.rect.origin != origin, target.rect.minX.isFinite, target.rect.minY.isFinite else { return offset }
    return CGPoint(x: target.rect.minX - pass.insets.left, y: target.rect.minY - pass.insets.top)
}

/// A reader's request, animated when it is made in a transaction that is.
internal func scrollRead(_ id: AnyHashable, anchor: UnitPoint?) -> ScrollRequest {
    ScrollRequest(kind: .read(id, anchor), animation: CurrentTransaction.value.animation)
}

/// UIKit's animated scroll of a scroll view's container.
@MainActor internal func animatingScroll(_ scroll: ScrollViewContainer, animated: Bool, _ set: () -> Void) {
    let start = scroll.contentOffset
    set()
    if animated && UIView.areAnimationsEnabled && scroll.contentOffset != start {
        ScrollPhases.of(scroll).animate(scroll, engine: scroll.engine, from: start, duration: 0.25)
    }
}

/// What a scroll view has done with what a program asked of it.
@MainActor internal final class ScrollPlacement {
    private var settings = ScrollSettings()
    private var position: ScrollPosition?
    private var viewID: ScrollID?
    private var pass: ScrollPass?
    private var animationStart: (offset: CGPoint, duration: TimeInterval)?
    /// What the last picture showed, for a finger.
    private var shown: (targets: [(tag: ScrollTag, rect: CGRect)], environment: EnvironmentValues)
        = ([], EnvironmentValues())

    /// The offset of this pass before its requests are resolved, which it may add to.
    /// `old` is what the scroll view held before the pass.
    func place(_ offset: CGPoint, in pass: ScrollPass, old: (offset: CGPoint, installed: Bool), lazy: Bool,
               settings: ScrollSettings, environment: EnvironmentValues, animation: Animation?,
               request: inout ScrollRequest?) -> CGPoint {
        let previous = self.pass
        self.settings = settings
        self.pass = pass
        let bound = settings.position?.wrappedValue
        let ids = settings.ids?.get()
        let first = !old.installed
        let changed = !first && previous.map { $0.content != pass.content || $0.viewport != pass.viewport } == true
        var result = offset
        var asked: ScrollRequest.Kind?

        if first {
            var placed = pass.rest
            let initial = settings.anchor(for: .initialOffset), alignment = settings.anchor(for: .alignment)
            for axis in [Axis.Set.horizontal, .vertical] {
                guard let anchor = pass.isShort(axis) ? alignment : initial else { continue }
                if axis == .horizontal { placed.x = pass.anchored(anchor).x } else { placed.y = pass.anchored(anchor).y }
            }
            result = placed
            if let bound {
                switch bound.place {
                case .nowhere, .user: break
                // The start yields to a default anchor (default_anchor_against_bound_position).
                case .edge(.top), .edge(.leading): break
                case .view(let id, let anchor):
                    // Only a lazy stack knows where an identity is before it has laid out.
                    if lazy { asked = .view(id.erased, anchor ?? settings.boundAnchor ?? .top) }
                default: asked = target(of: bound, in: pass)
                }
            }
            if lazy, let ids { asked = .view(ids.erased, settings.boundAnchor ?? .top) }
        } else {
            if changed, let previous {
                let followed: Bool
                (result, followed) = kept(offset, old: old.offset, previous: previous, pass: pass)
                if lazy {
                    switch bound?.place {
                    case .edge, .point, .x, .y:
                        if previous.content != pass.content, let bound { asked = .again(bound.place, shown: shown.targets) }
                    default:
                        if previous.content != pass.content && !followed { asked = rowsShown(at: old.offset, in: pass) }
                    }
                }
            }
            if let bound, bound != position {
                if case .view(let id, _) = bound.place {
                    // The call's anchor places nothing (scroll_to_id_with_anchors); the modifier's does.
                    asked = .view(id.erased, settings.boundAnchor)
                } else {
                    asked = target(of: bound, in: pass)
                }
            }
            if let ids, ids != viewID { asked = .view(ids.erased, settings.boundAnchor) }
        }
        position = bound
        viewID = ids

        if let asked {
            let behavior = settings.behavior
            // At first only alignment to views acts (paging_and_aligned_initial_place).
            var made = ScrollRequest(kind: asked, environment: environment)
            if !made.keepsPlace {
                made.behavior = !first || behavior is ViewAlignedScrollTargetBehavior ? behavior : nil
                made.animation = first ? nil : animation
            }
            // Keeping the rows gives way to a scroll already asked for, such as a reader's.
            if !made.keepsPlace || request == nil { request = made }
        } else if first, settings.behavior is ViewAlignedScrollTargetBehavior {
            request = ScrollRequest(kind: .offset(result), behavior: settings.behavior, environment: environment)
        }
        // A change of the view's size asks a behavior for a target at the content's start
        // (custom_target_calls_for_height_change).
        if !first, previous?.viewport != pass.viewport, let behavior = settings.behavior,
           !(behavior is any SystemScrollBehavior) {
            _ = scrollSettled(pass.rest, by: behavior, pass: pass, targets: [], environment: environment, anchor: nil)
        }
        return result
    }

    /// The request that keeps the rows on screen in place, for a view scrolled away from its start.
    private func rowsShown(at offset: CGPoint, in pass: ScrollPass) -> ScrollRequest.Kind? {
        let horizontal = pass.axes == .horizontal
        let start = horizontal ? offset.x + pass.insets.left : offset.y + pass.insets.top
        guard start > 0, let first = shown.targets.firstIndex(where: {
            (horizontal ? $0.rect.maxX : $0.rect.maxY) > start
        }) else { return nil }
        return .keep(shown: shown.targets, first: first, from: offset)
    }

    private func target(of position: ScrollPosition, in pass: ScrollPass) -> ScrollRequest.Kind? {
        switch position.place {
        case .edge(let edge): return .edge(edge)
        case .point(let point):
            return .offset(pass.clamped(CGPoint(x: point.x - pass.insets.left, y: point.y - pass.insets.top)))
        // The other coordinate is zero, not the start under the inset (scroll_to_points_and_coordinates).
        case .x(let x): return .offset(pass.clamped(CGPoint(x: x - pass.insets.left, y: 0)))
        case .y(let y): return .offset(pass.clamped(CGPoint(x: 0, y: y - pass.insets.top)))
        case .nowhere, .view, .user: return nil
        }
    }

    /// The offset after the content or the view changed size: content at an anchored place stays there,
    /// and `followed` says that it was at one.
    private func kept(_ offset: CGPoint, old: CGPoint, previous: ScrollPass,
                      pass: ScrollPass) -> (CGPoint, followed: Bool) {
        var result = offset
        var followed = false
        if let anchor = settings.anchor(for: .sizeChanges) {
            let before = previous.anchored(anchor), after = pass.clamped(pass.anchored(anchor))
            if abs(old.x - before.x) < 0.5 && !pass.isShort(.horizontal) {
                result.x = after.x
                followed = followed || pass.axes.contains(.horizontal)
            }
            if abs(old.y - before.y) < 0.5 && !pass.isShort(.vertical) {
                result.y = after.y
                followed = followed || pass.axes.contains(.vertical)
            }
        }
        if let anchor = settings.anchor(for: .alignment) {
            if pass.isShort(.horizontal) { result.x = pass.anchored(anchor).x }
            if pass.isShort(.vertical) { result.y = pass.anchored(anchor).y }
            if !followed, pass.axes.contains(.vertical), previous.isShort(.vertical), !pass.isShort(.vertical),
               anchor.y > 0, abs(old.y - previous.anchored(anchor).y) < 0.5 {
                result.y = pass.clamped(pass.anchored(anchor)).y
                followed = true
            }
        }
        return (result, followed)
    }

    /// Before the content is moved to where a request puts it.
    func begin(_ request: ScrollRequest, at start: CGPoint) {
        animationStart = request.animation.map { (start, scrollDuration($0)) }
    }

    /// The pass has put the content in place.
    func finish(_ scroll: ScrollViewContainer, targets: [(tag: ScrollTag, rect: CGRect)],
                environment: EnvironmentValues) {
        shown = (targets, environment)
        if let start = animationStart {
            animationStart = nil
            if start.offset != scroll.contentOffset {
                ScrollPhases.of(scroll).animate(scroll, engine: scroll.engine, from: start.offset, duration: start.duration)
            }
        }
        scroll.fingerChanged = { [weak self, weak scroll] finger in
            guard let self, let scroll else { return }
            self.follow(finger, of: scroll)
        }
    }

    // MARK: A finger

    private func follow(_ finger: NashiScrollFinger, of scroll: ScrollViewContainer) {
        let phases = ScrollPhases.of(scroll)
        switch finger {
        case .down, .scrolling:
            break
        case .moved:
            scroll.draggedByFinger = true
            report(scroll)
        case .lifted:
            if scroll.draggedByFinger {
                scroll.draggedByFinger = false
                scroll.engine?.invalidate()
            }
            if phases.phase == .interacting, let behavior = settings.behavior, let pass {
                var current = pass
                current.content = scroll.contentSize
                let settled = current.clamped(scrollSettled(scroll.contentOffset, by: behavior, pass: current,
                    targets: shown.targets, environment: shown.environment))
                if settled != scroll.contentOffset {
                    scroll.contentOffset = settled
                    report(scroll)
                }
            }
        }
        dragged(finger, over: scroll, engine: scroll.engine, keyboard: settings.keyboard)
    }

    /// What the user's scroll reports: the view of the target layout nearest the anchor's part of the region.
    private func report(_ scroll: ScrollViewContainer) {
        guard let pass, settings.position != nil || settings.ids != nil else { return }
        let anchor = settings.boundAnchor ?? .topLeading
        let horizontal = pass.axes == .horizontal
        let start = horizontal ? scroll.contentOffset.x + pass.insets.left : scroll.contentOffset.y + pass.insets.top
        let length = horizontal ? pass.region.width : pass.region.height
        let part = horizontal ? anchor.x : anchor.y
        func distance(_ rect: CGRect) -> CGFloat {
            let place = horizontal ? rect.minX + part * rect.width : rect.minY + part * rect.height
            return abs(place - start - part * length)
        }
        let targets = outermost(shown.targets.filter(\.tag.inLayout))
        let id = targets.min { distance($0.rect) < distance($1.rect) }.map { ScrollID(erased: $0.tag.id) }
        if let binding = settings.ids, let id, id != viewID {
            viewID = id
            binding.set(id)
        }
        if let binding = settings.position {
            var value = binding.wrappedValue
            let reported = id.flatMap { value.idType == ObjectIdentifier(type(of: $0.erased.base)) ? $0 : nil }
            if value.isPositionedByUser && value.viewID.map({ ScrollID(base: $0) }) == reported { return }
            value.report(reported)
            position = value
            binding.wrappedValue = value
        }
    }
}
