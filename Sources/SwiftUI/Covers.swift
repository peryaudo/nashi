// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/Covers.md.

import Foundation
import UIKit
internal import NashiRuntime

public protocol CustomPresentationDetent {
    typealias Context = PresentationDetent.Context
    static func height(in context: Self.Context) -> CGFloat?
}

public struct PresentationDetent: Hashable, Sendable {
    @dynamicMemberLookup public struct Context {
        public let maxDetentValue: CGFloat
        // T4: the defaults and the window's color scheme, not what is written around the sheet.
        let environment: EnvironmentValues
        public subscript<T>(dynamicMember keyPath: KeyPath<EnvironmentValues, T>) -> T { environment[keyPath: keyPath] }
    }

    fileprivate enum Kind: Hashable, Sendable {
        case large, medium
        case height(CGFloat)
        case fraction(CGFloat)
        case custom(ObjectIdentifier, @Sendable (Context) -> CGFloat?)

        static func == (lhs: Kind, rhs: Kind) -> Bool {
            switch (lhs, rhs) {
            case (.large, .large), (.medium, .medium): true
            case let (.height(a), .height(b)), let (.fraction(a), .fraction(b)): a == b
            case let (.custom(a, _), .custom(b, _)): a == b
            default: false
            }
        }

        func hash(into hasher: inout Hasher) {
            switch self {
            case .large: hasher.combine(0)
            case .medium: hasher.combine(1)
            case .height(let value): hasher.combine(2); hasher.combine(value)
            case .fraction(let value): hasher.combine(3); hasher.combine(value)
            case .custom(let type, _): hasher.combine(4); hasher.combine(type)
            }
        }
    }
    fileprivate let kind: Kind

    public static var large: PresentationDetent { PresentationDetent(kind: .large) }
    public static var medium: PresentationDetent { PresentationDetent(kind: .medium) }
    public static func custom<D>(_ type: D.Type) -> PresentationDetent where D : CustomPresentationDetent {
        nonisolated(unsafe) let type = type
        return PresentationDetent(kind: .custom(ObjectIdentifier(type), { type.height(in: $0) }))
    }
    public static func fraction(_ fraction: CGFloat) -> PresentationDetent { PresentationDetent(kind: .fraction(fraction)) }
    public static func height(_ height: CGFloat) -> PresentationDetent { PresentationDetent(kind: .height(height)) }

    // The height above the bottom safe area that the sheet rests at; `maximum` is the large one.
    @MainActor fileprivate func restingHeight(maximum: CGFloat, dark: Bool) -> CGFloat {
        let height: CGFloat
        switch kind {
        case .large: return maximum
        case .medium:
            // Q1: one value, recorded on the screen of this height.
            guard UIScreen.main.bounds.height == 874 else { nashiUnimplemented("PresentationDetent.medium") }
            height = CGFloat(1307) / 3
        case .height(let value):
            guard !value.isNaN else { nashiUnimplemented("PresentationDetent.height(_:)") }
            // Q2: a height of zero rests at ten points.
            height = value <= 0 ? 10 : value
        case .fraction(let value):
            guard !value.isNaN else { nashiUnimplemented("PresentationDetent.fraction(_:)") }
            height = max(0, value) * maximum
        case .custom(_, let resolve):
            var environment = EnvironmentValues()
            if dark { environment.colorScheme = .dark }
            let value = resolve(Context(maxDetentValue: maximum, environment: environment)) ?? 0
            guard !value.isNaN else { nashiUnimplemented("PresentationDetent.custom(_:)") }
            height = max(0, value)
        }
        return min(height, maximum)
    }
}

private struct DetentsValue {
    var detents: Set<PresentationDetent>
    var selection: Binding<PresentationDetent>?
}

private enum DetentsKey: PreferenceKey {
    static var defaultValue: DetentsValue? { nil }
    static func reduce(value: inout DetentsValue?, nextValue: () -> DetentsValue?) { value = value ?? nextValue() }
}

private enum DragIndicatorKey: PreferenceKey {
    static var defaultValue: Visibility? { nil }
    static func reduce(value: inout Visibility?, nextValue: () -> Visibility?) { value = value ?? nextValue() }
}

private enum DismissDisabledKey: PreferenceKey {
    static var defaultValue: Bool { false }
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = value || nextValue() }
}

@_silgen_name("_NashiSheetCard")
@MainActor
private func nashiSheetCard(_ controller: UIViewController) -> UIView?

@_silgen_name("_NashiPlaceSheet")
@MainActor
private func nashiPlaceSheet(_ controller: UIViewController, _ height: CGFloat, _ lowest: CGFloat,
                             _ indicator: Bool) -> (scale: CGFloat, bottom: CGFloat)

// What one presented sheet or cover takes from its content: the height it rests at, the drag
// indicator, the refusal of gestures, and the drags themselves.
@MainActor internal final class PresentationState {
    var itemID: AnyHashable?
    private weak var controller: UIViewController?
    private let isCover: Bool
    private let dismiss: @MainActor () -> Void
    private var detents: Set<PresentationDetent> = [.large]
    private var selection: Binding<PresentationDetent>?
    private var current: PresentationDetent?
    private var disabled = false
    // The scale of a floating sheet, and nil for one that fills its place.
    private var scale: CGFloat?
    private var placed: (height: CGFloat, lowest: CGFloat, indicator: Bool)?
    // What the detents were last asked with, until the sheet is gone.
    private var screen: (maximum: CGFloat, dark: Bool)?

    init(controller: UIViewController, isCover: Bool, dismiss: @escaping @MainActor () -> Void) {
        self.controller = controller
        self.isCover = isCover
        self.dismiss = dismiss
    }

    private var card: UIView? { controller.flatMap { isCover ? nil : nashiSheetCard($0) } }

    // Content is laid out in the sheet's own points: the scale is off while a render runs, and
    // the end of the render, which may have placed the card anew, puts it on.
    func beginRender(_ engine: ViewEngine, frame: inout CGRect) -> (() -> Void)? {
        guard !isCover, let host = engine.host else { return nil }
        if scale != nil || engine.detachedSheetInsets != nil, let card, host.window != nil {
            card.layer.setAffineTransform(.identity)
            frame = host.convert(host.bounds.inset(by: engine.detachedSheetInsets ?? .zero), to: host.window)
        }
        return { [weak self] in
            guard let self, let scale = self.scale else { return }
            self.card?.layer.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        }
    }

    // A rect of the layout, as the window has it.
    func globalRect(_ rect: CGRect) -> CGRect {
        guard let scale, let card, let parent = card.superview else { return rect }
        let center = parent.convert(card.center, to: nil)
        return CGRect(x: center.x + scale * (rect.minX - center.x), y: center.y + scale * (rect.minY - center.y),
                      width: scale * rect.width, height: scale * rect.height)
    }

    // A point of the window, as the layout has it.
    func layoutPoint(_ point: CGPoint) -> CGPoint {
        guard let scale, let card, let parent = card.superview else { return point }
        let center = parent.convert(card.center, to: nil)
        return CGPoint(x: center.x + (point.x - center.x) / scale, y: center.y + (point.y - center.y) / scale)
    }

    private var maximum: CGFloat {
        guard let window = card?.window else { return 0 }
        return window.bounds.height - window.safeAreaInsets.top - window.safeAreaInsets.bottom
    }

    func apply(_ preferences: Preferences, to engine: ViewEngine) {
        guard let controller else { return }
        disabled = preferences[ObjectIdentifier(DismissDisabledKey.self)]?.value as? Bool ?? false
        controller.isModalInPresentation = disabled
        guard !isCover else { return }
        guard let card, let window = card.window else {
            // The dismissed sheet asks its detents for their heights once more.
            if let last = screen {
                screen = nil
                for detent in detents { _ = detent.restingHeight(maximum: last.maximum, dark: last.dark) }
            }
            return
        }
        let value = preferences[ObjectIdentifier(DetentsKey.self)].flatMap { $0.value as! DetentsValue? }
        detents = value.map(\.detents).flatMap { $0.isEmpty ? nil : $0 } ?? [.large]
        selection = value?.selection
        let visibility = preferences[ObjectIdentifier(DragIndicatorKey.self)].flatMap { $0.value as! Visibility? } ?? .automatic
        // Read on the root node, so that a change of the selection renders this sheet again.
        let chosen = selection.map { binding in EvaluationContext.evaluate(on: engine.root) { binding.wrappedValue } }
        if window.bounds.width > window.bounds.height {
            guard detents == [.large] else { nashiUnimplemented("View.presentationDetents(_:) at a compact height") }
        }
        let maximum = maximum
        let resting: PresentationDetent
        if let chosen, detents.contains(chosen) {
            resting = chosen
        } else if let current, detents.contains(current) {
            resting = current
        } else {
            resting = detents.count == 1 ? detents.first!
                : detents.min { resolved($0) < resolved($1) }!
        }
        current = resting
        screen = (maximum, dark)
        let height = resolved(resting)
        let indicator = visibility == .visible || (visibility == .automatic && detents.count > 1)
        place(height: height, lowest: detents.map { resolved($0) }.min()!, indicator: indicator, engine: engine)
    }

    private var dark: Bool { card?.traitCollection.userInterfaceStyle == .dark }

    private func resolved(_ detent: PresentationDetent) -> CGFloat {
        detent.restingHeight(maximum: maximum, dark: dark)
    }

    private func place(height: CGFloat, lowest: CGFloat, indicator: Bool, engine: ViewEngine) {
        guard let controller, let host = engine.host else { return }
        // A large sheet with no other detent and no indicator is as it was presented.
        if placed == nil && lowest >= maximum && !indicator { return }
        if let placed, placed == (height, lowest, indicator) { return }
        let before = engine.detachedSheetInsets
        let resized = placed.map { $0.height != height } ?? (height < maximum)
        placed = (height, lowest, indicator)
        let result = nashiPlaceSheet(controller, height, lowest, indicator)
        let floating = result.scale < 1
        scale = floating ? result.scale : nil
        // A large sheet with its bottom safe area is left to UIKit's insets.
        engine.detachedSheetInsets = floating || result.bottom != host.window?.safeAreaInsets.bottom
            ? UIEdgeInsets(top: 0, left: 0, bottom: result.bottom, right: 0) : nil
        guard resized || before != engine.detachedSheetInsets else { return }
        // The render in progress goes around again in the new place, which the card has
        // without its scale.
        let insets = engine.detachedSheetInsets ?? host.safeAreaInsets
        engine.render(host.root, in: host.convert(host.bounds.inset(by: insets), to: host.window))
    }

    // MARK: Drags. The thresholds and the order are the target's own (memo, "Not reachable by a probe").

    private var start: (point: CGPoint, time: TimeInterval)?
    private var dragging = false
    private var restingCenter = CGPoint.zero

    func touchBegan(_ touch: UITouch) {
        dragging = false
        start = isCover ? nil : (touch.location(in: nil), touch.timestamp)
    }

    // Whether the touch is the sheet's from here on.
    func touchMoved(_ touch: UITouch) -> Bool {
        guard let start, let card else { return false }
        let point = touch.location(in: nil)
        let distance = point.y - start.point.y
        if !dragging {
            guard abs(distance) > 10, abs(distance) > abs(point.x - start.point.x),
                  distance > 0 || detents.count > 1 else { return false }
            dragging = true
            restingCenter = card.center
        }
        card.center.y = restingCenter.y + (distance > 0 && disabled ? distance / 4 : max(distance, -40))
        return true
    }

    func touchEnded(_ touch: UITouch) -> Bool {
        guard let start, let card, dragging else { self.start = nil; return false }
        let distance = touch.location(in: nil).y - start.point.y
        let elapsed = touch.timestamp - start.time
        // Where the drag would end a fifth of a second on at its speed.
        let reach = elapsed > 0 ? distance + distance / CGFloat(elapsed) * 0.2 : distance
        self.start = nil
        dragging = false
        card.center = restingCenter
        let heights = detents.map { ($0, resolved($0)) }
        guard let current, let shown = heights.first(where: { $0.0 == current })?.1,
              let lowest = heights.map(\.1).min() else { return true }
        let projected = shown - reach
        if !disabled && reach > 0 && projected < lowest / 2 {
            dismiss()
        } else {
            let nearest = heights.min { abs($0.1 - projected) < abs($1.1 - projected) }!.0
            if nearest != current {
                self.current = nearest
                selection?.wrappedValue = nearest
                controller?.view.setNeedsLayout()
            }
        }
        return true
    }

    func touchCancelled() {
        if dragging { card?.center = restingCenter }
        dragging = false
        start = nil
    }
}

// A preference of the presentation. The view it is written on stays one unit for the layout
// around it, which would otherwise place its members without collecting what it says.
internal nonisolated struct PresentationPreferenceView<Content: View, Key: PreferenceKey>: View, LayoutView {
    let content: Content
    let value: Key.Value
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        PreferenceView<Content, Key>(content: content, value: value)
            .layout(engine: engine, node: node, environment: environment, revision: revision).keptWhole
    }
}

extension ViewLayout {
    // A stack places a single view's members without collecting the preferences around them.
    var keptWhole: ViewLayout {
        var layout = self
        if count <= 1 { layout.members = nil }
        return layout
    }
}

extension ViewEngine {
    // A floating sheet's content is laid out unscaled; its global coordinates are not.
    func globalRect(_ rect: CGRect) -> CGRect { presentation?.globalRect(rect) ?? rect }
}

// An item shows as a Boolean that is true while there is a value. A value of another identity
// first closes what is shown, with no write, and the next update presents it.
internal nonisolated struct ItemSheetView<Presenter: View, Item: Identifiable, Content: View>: View, LayoutView {
    let presenter: Presenter
    let item: Binding<Item?>
    let onDismiss: (() -> Void)?
    let content: (Item) -> Content
    let isCover: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let item = item
        let value = EvaluationContext.evaluate(on: node) { item.wrappedValue }
        let shownID = node.sheet?.engine.presentation?.itemID
        let replaced = value.map { shownID != nil && shownID != AnyHashable($0.id) } ?? false
        let shown = Binding<Bool>(get: { item.wrappedValue != nil && !replaced },
                                  set: { if !$0 && !replaced { item.wrappedValue = nil } })
        let content = content
        // I2: a cover that gives way to another value runs no `onDismiss`, and its content
        // leaves the screen already showing the new value.
        let leaving = replaced && isCover
        if leaving, let value, let mount = node.sheet, !mount.dismissing {
            engine.enqueueUpdate { mount.leave(showing: node.sheetContent { content(value) }) }
        }
        let sheet = SheetView(presenter: presenter, binding: shown, onDismiss: leaving ? nil : onDismiss,
                              content: { content(value!) }, isCover: isCover)
        let layout = sheet.layout(engine: engine, node: node, environment: environment, revision: revision)
        if let value, !replaced { node.sheet?.engine.presentation?.itemID = AnyHashable(value.id) }
        return layout
    }
}

private extension SheetMount {
    // The cover moves below the screen, keeping its safe area, and then takes the new content.
    func leave(showing content: AnyView) {
        guard let view = controller.viewIfLoaded, let window = view.window else { return }
        view.transform = CGAffineTransform(translationX: 0, y: window.bounds.height)
        view.setNeedsLayout()
        view.layoutIfNeeded()
        controller.rootView = content
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }
}

public extension View {
    nonisolated func sheet<Item, Content>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View where Item : Identifiable, Content : View {
        ItemSheetView(presenter: self, item: item, onDismiss: onDismiss, content: content, isCover: false)
    }
    nonisolated func fullScreenCover<Item, Content>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View where Item : Identifiable, Content : View {
        ItemSheetView(presenter: self, item: item, onDismiss: onDismiss, content: content, isCover: true)
    }
    nonisolated func presentationDetents(_ detents: Set<PresentationDetent>) -> some View {
        PresentationPreferenceView<Self, DetentsKey>(content: self, value: DetentsValue(detents: detents))
    }
    nonisolated func presentationDetents(_ detents: Set<PresentationDetent>, selection: Binding<PresentationDetent>) -> some View {
        PresentationPreferenceView<Self, DetentsKey>(content: self, value: DetentsValue(detents: detents, selection: selection))
    }
    nonisolated func presentationDragIndicator(_ visibility: Visibility) -> some View {
        PresentationPreferenceView<Self, DragIndicatorKey>(content: self, value: visibility)
    }
    nonisolated func interactiveDismissDisabled(_ isDisabled: Bool = true) -> some View {
        PresentationPreferenceView<Self, DismissDisabledKey>(content: self, value: isDisabled)
    }
}
