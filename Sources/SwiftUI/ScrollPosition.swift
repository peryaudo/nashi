// SPDX-License-Identifier: Apache-2.0
// Scroll positions, anchors, geometry, phases, target behaviors and keyboard dismissal.
// See docs/spec/SwiftUI/ScrollPosition.md.

import Foundation
import CoreGraphics

// An opaque or typed result needs a return of its own type beside its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

// MARK: - ScrollPosition

public struct ScrollPosition: Equatable, Sendable {
    public init(id: some Hashable & Sendable, anchor: UnitPoint? = nil) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(id:anchor:)")
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(idType:)")
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, edge: Edge) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(idType:edge:)")
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, point: CGPoint) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(idType:point:)")
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, x: CGFloat) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(idType:x:)")
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, x: CGFloat, y: CGFloat) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(idType:x:y:)")
    }
    public init(idType: (some Hashable & Sendable).Type = Never.self, y: CGFloat) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.init(idType:y:)")
    }

    public var edge: Edge? { nashiUnimplemented("ScrollPosition.edge", returning: Edge?.self) }
    public var isPositionedByUser: Bool {
        get { nashiUnimplemented("ScrollPosition.isPositionedByUser", returning: Bool.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollPosition.isPositionedByUser") }
    }
    public var point: CGPoint? { nashiUnimplemented("ScrollPosition.point", returning: CGPoint?.self) }
    public var viewID: (any Hashable & Sendable)? {
        nashiUnimplemented("ScrollPosition.viewID", returning: (any Hashable & Sendable)?.self)
    }
    public var x: CGFloat? { nashiUnimplemented("ScrollPosition.x", returning: CGFloat?.self) }
    public var y: CGFloat? { nashiUnimplemented("ScrollPosition.y", returning: CGFloat?.self) }

    public mutating func scrollTo(edge: Edge) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.scrollTo(edge:)")
    }
    public mutating func scrollTo(id: some Hashable & Sendable, anchor: UnitPoint? = nil) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.scrollTo(id:anchor:)")
    }
    public mutating func scrollTo(point: CGPoint) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.scrollTo(point:)")
    }
    public mutating func scrollTo(x: CGFloat) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.scrollTo(x:)")
    }
    public mutating func scrollTo(x: CGFloat, y: CGFloat) {
        NashiRuntime.nashiUnimplemented("ScrollPosition.scrollTo(x:y:)")
    }

    public func viewID<T>(type: T.Type) -> T? where T: Hashable, T: Sendable {
        nashiUnimplemented("ScrollPosition.viewID(type:)", returning: T?.self)
    }

    public static func == (lhs: ScrollPosition, rhs: ScrollPosition) -> Bool {
        nashiUnimplemented("ScrollPosition.==(_:_:)", returning: Bool.self)
    }
}

// MARK: - Anchor roles

public struct ScrollAnchorRole: Hashable, Sendable {
    public static var alignment: ScrollAnchorRole {
        nashiUnimplemented("ScrollAnchorRole.alignment", returning: ScrollAnchorRole.self)
    }
    public static var initialOffset: ScrollAnchorRole {
        nashiUnimplemented("ScrollAnchorRole.initialOffset", returning: ScrollAnchorRole.self)
    }
    public static var sizeChanges: ScrollAnchorRole {
        nashiUnimplemented("ScrollAnchorRole.sizeChanges", returning: ScrollAnchorRole.self)
    }
}

// MARK: - Geometry and phases

public struct ScrollGeometry: Equatable, Sendable, CustomDebugStringConvertible {
    public init(contentOffset: CGPoint, contentSize: CGSize, contentInsets: EdgeInsets, containerSize: CGSize) {
        NashiRuntime.nashiUnimplemented("ScrollGeometry.init(contentOffset:contentSize:contentInsets:containerSize:)")
    }
    public var contentOffset: CGPoint {
        get { nashiUnimplemented("ScrollGeometry.contentOffset", returning: CGPoint.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollGeometry.contentOffset") }
    }
    public var contentSize: CGSize {
        get { nashiUnimplemented("ScrollGeometry.contentSize", returning: CGSize.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollGeometry.contentSize") }
    }
    public var contentInsets: EdgeInsets {
        get { nashiUnimplemented("ScrollGeometry.contentInsets", returning: EdgeInsets.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollGeometry.contentInsets") }
    }
    public var containerSize: CGSize {
        get { nashiUnimplemented("ScrollGeometry.containerSize", returning: CGSize.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollGeometry.containerSize") }
    }
    public var bounds: CGRect { nashiUnimplemented("ScrollGeometry.bounds", returning: CGRect.self) }
    public var visibleRect: CGRect { nashiUnimplemented("ScrollGeometry.visibleRect", returning: CGRect.self) }
    public var debugDescription: String {
        nashiUnimplemented("ScrollGeometry.debugDescription", returning: String.self)
    }
    public static func == (lhs: ScrollGeometry, rhs: ScrollGeometry) -> Bool {
        nashiUnimplemented("ScrollGeometry.==(_:_:)", returning: Bool.self)
    }
}

@frozen public enum ScrollPhase: BitwiseCopyable, Hashable, Sendable, CustomDebugStringConvertible {
    case idle
    case tracking
    case interacting
    case decelerating
    case animating

    public var isScrolling: Bool { nashiUnimplemented("ScrollPhase.isScrolling", returning: Bool.self) }
    public var debugDescription: String {
        nashiUnimplemented("ScrollPhase.debugDescription", returning: String.self)
    }
}

public struct ScrollPhaseChangeContext {
    public var geometry: ScrollGeometry {
        nashiUnimplemented("ScrollPhaseChangeContext.geometry", returning: ScrollGeometry.self)
    }
    public var velocity: CGVector? {
        nashiUnimplemented("ScrollPhaseChangeContext.velocity", returning: CGVector?.self)
    }
}

// MARK: - Target behaviors

public struct ScrollTarget: Hashable {
    public var rect: CGRect {
        get { nashiUnimplemented("ScrollTarget.rect", returning: CGRect.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollTarget.rect") }
    }
    public var anchor: UnitPoint? {
        get { nashiUnimplemented("ScrollTarget.anchor", returning: UnitPoint?.self) }
        set { NashiRuntime.nashiUnimplemented("ScrollTarget.anchor") }
    }
    public static func == (lhs: ScrollTarget, rhs: ScrollTarget) -> Bool {
        nashiUnimplemented("ScrollTarget.==(_:_:)", returning: Bool.self)
    }
    public func hash(into hasher: inout Hasher) {
        NashiRuntime.nashiUnimplemented("ScrollTarget.hash(into:)")
    }
}

@dynamicMemberLookup public struct ScrollTargetBehaviorContext {
    public var originalTarget: ScrollTarget {
        nashiUnimplemented("ScrollTargetBehaviorContext.originalTarget", returning: ScrollTarget.self)
    }
    public var velocity: CGVector {
        nashiUnimplemented("ScrollTargetBehaviorContext.velocity", returning: CGVector.self)
    }
    public var contentSize: CGSize {
        nashiUnimplemented("ScrollTargetBehaviorContext.contentSize", returning: CGSize.self)
    }
    public var containerSize: CGSize {
        nashiUnimplemented("ScrollTargetBehaviorContext.containerSize", returning: CGSize.self)
    }
    public var axes: Axis.Set {
        nashiUnimplemented("ScrollTargetBehaviorContext.axes", returning: Axis.Set.self)
    }
    public subscript<T>(dynamicMember keyPath: KeyPath<EnvironmentValues, T>) -> T {
        nashiUnimplemented("ScrollTargetBehaviorContext.subscript(dynamicMember:)", returning: T.self)
    }
}

public protocol ScrollTargetBehavior {
    typealias TargetContext = ScrollTargetBehaviorContext
    func updateTarget(_ target: inout ScrollTarget, context: Self.TargetContext)
}

public struct PagingScrollTargetBehavior: ScrollTargetBehavior {
    public init() {
        NashiRuntime.nashiUnimplemented("PagingScrollTargetBehavior.init()")
    }
    public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        NashiRuntime.nashiUnimplemented("PagingScrollTargetBehavior.updateTarget(_:context:)")
    }
}

public struct ViewAlignedScrollTargetBehavior: ScrollTargetBehavior {
    public struct LimitBehavior {
        public static var automatic: LimitBehavior {
            nashiUnimplemented("ViewAlignedScrollTargetBehavior.LimitBehavior.automatic", returning: LimitBehavior.self)
        }
        public static var always: LimitBehavior {
            nashiUnimplemented("ViewAlignedScrollTargetBehavior.LimitBehavior.always", returning: LimitBehavior.self)
        }
        public static var alwaysByFew: LimitBehavior {
            nashiUnimplemented("ViewAlignedScrollTargetBehavior.LimitBehavior.alwaysByFew", returning: LimitBehavior.self)
        }
        public static var alwaysByOne: LimitBehavior {
            nashiUnimplemented("ViewAlignedScrollTargetBehavior.LimitBehavior.alwaysByOne", returning: LimitBehavior.self)
        }
        public static var never: LimitBehavior {
            nashiUnimplemented("ViewAlignedScrollTargetBehavior.LimitBehavior.never", returning: LimitBehavior.self)
        }
    }

    public init(limitBehavior: LimitBehavior = .automatic) {
        NashiRuntime.nashiUnimplemented("ViewAlignedScrollTargetBehavior.init(limitBehavior:)")
    }
    public init(anchor: UnitPoint?) {
        NashiRuntime.nashiUnimplemented("ViewAlignedScrollTargetBehavior.init(anchor:)")
    }
    public init(limitBehavior: LimitBehavior, anchor: UnitPoint?) {
        NashiRuntime.nashiUnimplemented("ViewAlignedScrollTargetBehavior.init(limitBehavior:anchor:)")
    }
    public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        NashiRuntime.nashiUnimplemented("ViewAlignedScrollTargetBehavior.updateTarget(_:context:)")
    }
}

public extension ScrollTargetBehavior where Self == PagingScrollTargetBehavior {
    static var paging: PagingScrollTargetBehavior {
        nashiUnimplemented("ScrollTargetBehavior.paging", returning: PagingScrollTargetBehavior.self)
    }
}

public extension ScrollTargetBehavior where Self == ViewAlignedScrollTargetBehavior {
    static var viewAligned: ViewAlignedScrollTargetBehavior {
        nashiUnimplemented("ScrollTargetBehavior.viewAligned", returning: ViewAlignedScrollTargetBehavior.self)
    }
    static func viewAligned(limitBehavior: ViewAlignedScrollTargetBehavior.LimitBehavior) -> Self {
        nashiUnimplemented("ScrollTargetBehavior.viewAligned(limitBehavior:)", returning: Self.self)
    }
    static func viewAligned(anchor: UnitPoint?) -> Self {
        nashiUnimplemented("ScrollTargetBehavior.viewAligned(anchor:)", returning: Self.self)
    }
    static func viewAligned(limitBehavior: ViewAlignedScrollTargetBehavior.LimitBehavior,
                            anchor: UnitPoint?) -> Self {
        nashiUnimplemented("ScrollTargetBehavior.viewAligned(limitBehavior:anchor:)", returning: Self.self)
    }
}

// MARK: - Keyboard dismissal

public struct ScrollDismissesKeyboardMode: Hashable, Sendable {
    public static var automatic: ScrollDismissesKeyboardMode {
        nashiUnimplemented("ScrollDismissesKeyboardMode.automatic", returning: ScrollDismissesKeyboardMode.self)
    }
    public static var immediately: ScrollDismissesKeyboardMode {
        nashiUnimplemented("ScrollDismissesKeyboardMode.immediately", returning: ScrollDismissesKeyboardMode.self)
    }
    public static var interactively: ScrollDismissesKeyboardMode {
        nashiUnimplemented("ScrollDismissesKeyboardMode.interactively", returning: ScrollDismissesKeyboardMode.self)
    }
    public static var never: ScrollDismissesKeyboardMode {
        nashiUnimplemented("ScrollDismissesKeyboardMode.never", returning: ScrollDismissesKeyboardMode.self)
    }
}

// MARK: - Modifiers

public extension View {
    nonisolated func scrollPosition(_ position: Binding<ScrollPosition>, anchor: UnitPoint? = nil) -> some View {
        nashiUnimplemented("View.scrollPosition(_:anchor:)", returning: EmptyView.self)
    }
    nonisolated func scrollPosition(id: Binding<(some Hashable)?>, anchor: UnitPoint? = nil) -> some View {
        nashiUnimplemented("View.scrollPosition(id:anchor:)", returning: EmptyView.self)
    }
    nonisolated func defaultScrollAnchor(_ anchor: UnitPoint?) -> some View {
        nashiUnimplemented("View.defaultScrollAnchor(_:)", returning: EmptyView.self)
    }
    nonisolated func defaultScrollAnchor(_ anchor: UnitPoint?, for role: ScrollAnchorRole) -> some View {
        nashiUnimplemented("View.defaultScrollAnchor(_:for:)", returning: EmptyView.self)
    }
    nonisolated func onScrollGeometryChange<T>(for type: T.Type, of transform: @escaping (ScrollGeometry) -> T,
                                               action: @escaping (T, T) -> Void) -> some View where T: Equatable {
        nashiUnimplemented("View.onScrollGeometryChange(for:of:action:)", returning: EmptyView.self)
    }
    nonisolated func onScrollPhaseChange(_ action: @escaping (ScrollPhase, ScrollPhase) -> Void) -> some View {
        nashiUnimplemented("View.onScrollPhaseChange(_:)", returning: EmptyView.self)
    }
    nonisolated func onScrollPhaseChange(
        _ action: @escaping (ScrollPhase, ScrollPhase, ScrollPhaseChangeContext) -> Void) -> some View {
        nashiUnimplemented("View.onScrollPhaseChange(_:)", returning: EmptyView.self)
    }
    nonisolated func scrollTargetBehavior(_ behavior: some ScrollTargetBehavior) -> some View {
        nashiUnimplemented("View.scrollTargetBehavior(_:)", returning: EmptyView.self)
    }
    nonisolated func scrollTargetLayout(isEnabled: Bool = true) -> some View {
        nashiUnimplemented("View.scrollTargetLayout(isEnabled:)", returning: EmptyView.self)
    }
    nonisolated func scrollDismissesKeyboard(_ mode: ScrollDismissesKeyboardMode) -> some View {
        nashiUnimplemented("View.scrollDismissesKeyboard(_:)", returning: EmptyView.self)
    }
}
