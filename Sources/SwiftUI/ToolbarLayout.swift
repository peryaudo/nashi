// SPDX-License-Identifier: Apache-2.0

// Where the items of the toolbars stand and how the bars draw them: docs/spec/SwiftUI/Toolbars.md.

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

private protocol NavigationToolbarButton {}
extension Button: NavigationToolbarButton {}
extension Menu: NavigationToolbarButton {}

// A control's title is not a text of its own: no bar cuts it.
internal protocol TitleKeepingControl {}
extension TapLayoutView: TitleKeepingControl {}
extension ButtonLayout: TitleKeepingControl {}
extension NavigationLink: TitleKeepingControl {}
extension Toggle: TitleKeepingControl {}
extension Picker: TitleKeepingControl {}
extension Slider: TitleKeepingControl {}
extension TextField: TitleKeepingControl {}
extension SecureField: TitleKeepingControl {}

@MainActor internal struct NavigationToolbarInput {
    let placement: ToolbarItemPlacementKind
    let view: any View
    let node: ViewNode
    let environment: EnvironmentValues
    let revision: Int

    // Whether the label is evaluated again when it moves into the bar's host.
    var reevaluatesLabel: Bool { view is any NavigationToolbarButton }
}

@MainActor internal struct NavigationToolbarLayout {
    let layout: ViewLayout
    let input: NavigationToolbarInput
    // Which `toolbar` modifier of the screen gave the item: an outer one comes before the ones
    // inside it, and of two beside each other the first.
    var modifier = 0
    var node: ViewNode { input.node }

    var placement: ToolbarItemPlacementKind { input.placement }
    var isShown: Bool { layout.count > 0 && !layout.isHidden }
    var isAtBottom: Bool { placement == .bottomBar || placement == .status }
    var isAtTop: Bool { !isAtBottom && placement != .keyboard }
}

private struct ToolbarItemKey: Hashable { let path: [AnyHashable] }

// The oracle's tree holds private views of the capsule's size around a bar's items.
@MainActor internal final class NavigationButtonShapeView: UIView {}
@MainActor internal final class NavigationToolbarHostingView: UIView {}
@MainActor internal final class ToolbarBottomView: UIView {}
@MainActor internal final class ToolbarBackgroundView: UIView {}
@MainActor internal final class ToolbarOverflowView: UIImageView {}

private func isEmptyToolbarContent<V: View>(_ view: V) -> Bool {
    V.self == EmptyView.self || V.Body.self == EmptyView.self
}

/// The safe area a bottom toolbar takes from the content in a stack, and the height of its shapes.
internal enum ToolbarMetrics {
    static let bottomInset: CGFloat = 52
    static let bottomHeight: CGFloat = 48
    // How far above the content's safe end a stack's bottom shapes start.
    static let bottomRise: CGFloat = 42
}

/// The items of one screen with their frames and the shapes behind them, in window coordinates.
@MainActor internal struct ToolbarArrangement {
    var frames: [CGRect]
    var topShapes: [CGRect] = []
    var bottomShapes: [CGRect] = []
    var overflow: CGRect?

    private static let edge: CGFloat = 16
    private static let bottomEdge: CGFloat = 28
    private static let backSpan: CGFloat = 44 + 12
    private static let spacing: CGFloat = 8
    private static let bottomSpacing: CGFloat = 4
    private static let overflowWidth: CGFloat = 46

    private struct Cell {
        let index: Int
        let size: CGSize
        let width: CGFloat
    }

    // The points between a view and each end of its shape: `shared` with another shown item, or
    // the `only` one declared for its place (Toolbars memo, "Widths").
    private static func inset(_ item: NavigationToolbarLayout, shared: Bool, only: Bool, bottom: Bool) -> CGFloat {
        guard let button = item.layout.barButton else { return bottom ? 5 : 4 }
        if shared { return bottom ? 13 : 11 }
        if button.isImage { return 6 }
        // A lone text stands 16 inside, under a modifier too (SwiftUI/Menus `toolbar_lone_*`,
        // SwiftUI/SystemFont `lone_bar_*`).
        return (only || bottom) && item.layout.textSpacing?.isOneText == true ? 16 : 10
    }

    /// The cell of one of the `side`'s items, which `beside` more shown things share a shape with.
    private static func cell(_ items: [NavigationToolbarLayout], _ index: Int, side: [Int], beside: Int = 0,
                             width: CGFloat, bottom: Bool) -> Cell {
        let item = items[index]
        let shared = side.count { items[$0].isShown } + beside > 1
        let inset = inset(item, shared: shared, only: side.count + beside == 1, bottom: bottom)
        let minimum = bottom ? ToolbarMetrics.bottomHeight : 44
        // A text that is no button is offered what the smallest cell holds, and is cut to it, unless
        // it shares a shape in the navigation bar.
        let isCut = item.layout.barButton == nil && item.layout.isText && item.placement != .status
            && (bottom || !shared)
        let offer = isCut ? CGSize(width: minimum - 2 * inset, height: bottom ? minimum : 36)
            : CGSize(width: max(0, width - 2 * edge - 2 * inset), height: 36)
        var size = item.layout.size(offer)
        // A button in the bottom bar is as wide as its title, however long.
        if bottom && item.layout.barButton != nil {
            let ideal = item.layout.size(CGSize(width: CGFloat.nan, height: 36))
            if ideal.width > size.width { size = ideal }
        }
        return Cell(index: index, size: size, width: max(minimum, size.width + 2 * inset))
    }

    /// `rowTop` is the top of the bar's row of items, `bottomTop` that of the bottom shapes.
    init(_ items: [NavigationToolbarLayout], bounds: CGRect, rowTop: CGFloat, bottomTop: CGFloat, hasBack: Bool) {
        frames = items.map { _ in .zero }
        var leading: [Int] = [], trailing: [(rank: Int, index: Int)] = [], principal: [Int] = []
        var bottom: [Int] = [], status: [Int] = []
        var hasOverflow = false
        let shownOrder = items.enumerated().sorted { ($0.element.modifier, $0.offset) < ($1.element.modifier, $1.offset) }
        for (index, item) in shownOrder.map({ ($0.offset, $0.element) }) {
            switch item.placement {
            case .cancellationAction, .topBarLeading: leading.append(index)
            case .navigation:
                if hasBack { trailing.append((2, index)) } else { leading.append(index) }
            case .automatic: trailing.append((0, index))
            case .topBarTrailing: trailing.append((1, index))
            case .primaryAction: trailing.append((2, index))
            case .destructiveAction: trailing.append((3, index))
            case .confirmationAction: trailing.append((3, index))
            case .principal: principal.append(index)
            case .bottomBar: bottom.append(index)
            case .status: status.append(index)
            case .secondaryAction: hasOverflow = hasOverflow || !(item.input.view is Spacer)
            case .keyboard: break
            }
        }
        if (leading + trailing.map(\.index)).contains(where: { items[$0].input.view is Spacer }) {
            nashiUnimplemented("ToolbarItemGroup.init(placement:content:) with a Spacer in the navigation bar")
        }
        // Items that nothing places stand, unseen, at the origin.
        for (index, item) in items.enumerated() where item.placement == .keyboard || item.placement == .secondaryAction {
            let size = item.layout.size(CGSize(width: bounds.width, height: 36))
            frames[index] = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
        }
        func place(_ cell: Cell, x: CGFloat, top: CGFloat, height: CGFloat) {
            frames[cell.index] = CGRect(x: x + (cell.width - cell.size.width) / 2, y: top + (height - cell.size.height) / 2,
                                        width: cell.size.width, height: cell.size.height)
        }
        func shape(_ cells: [(Cell, CGFloat)], top: CGFloat, height: CGFloat) -> CGRect {
            cells.filter { items[$0.0.index].isShown }.reduce(CGRect.null) {
                $0.union(CGRect(x: $1.1, y: top, width: $1.0.width, height: height))
            }
        }

        var leadingEnd: CGFloat?
        var x = bounds.minX + Self.edge + (hasBack ? Self.backSpan : 0)
        let leadingCells = leading.map { Self.cell(items, $0, side: leading, width: bounds.width, bottom: false) }
        var placedCells: [(Cell, CGFloat)] = []
        for cell in leadingCells {
            place(cell, x: x, top: rowTop, height: 44)
            placedCells.append((cell, x))
            x += cell.width + Self.spacing
            leadingEnd = x - Self.spacing
        }
        let leadingShape = shape(placedCells, top: rowTop, height: 44)
        if !leadingShape.isNull { topShapes.append(leadingShape) }

        var trailingStart: CGFloat?
        x = bounds.maxX - Self.edge
        var trailingShape = CGRect.null
        if hasOverflow {
            x -= Self.overflowWidth
            let frame = CGRect(x: x, y: rowTop, width: Self.overflowWidth, height: 44)
            overflow = frame
            trailingShape = frame
            trailingStart = x
            x -= Self.spacing
        }
        placedCells = []
        for index in trailing.enumerated().sorted(by: { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) })
            .map(\.element.index).reversed() {
            let cell = Self.cell(items, index, side: trailing.map(\.index), beside: hasOverflow ? 1 : 0,
                                 width: bounds.width, bottom: false)
            x -= cell.width
            place(cell, x: x, top: rowTop, height: 44)
            placedCells.append((cell, x))
            trailingStart = x
            x -= Self.spacing
        }
        trailingShape = trailingShape.union(shape(placedCells, top: rowTop, height: 44))
        if !trailingShape.isNull { topShapes.append(trailingShape) }

        // The principal views stand in the middle of the bar, moved as little as the items beside them ask.
        if !principal.isEmpty {
            let left = leadingEnd.map { $0 + 12 } ?? bounds.minX + Self.edge + (hasBack ? Self.backSpan : 0)
            let right = trailingStart.map { $0 - 12 } ?? bounds.maxX - Self.edge
            let room = max(0, right - left)
            let sizes = principal.map { index -> CGSize in
                let ideal = items[index].layout.size(CGSize(width: CGFloat.nan, height: 36))
                return ideal.width <= room ? ideal : items[index].layout.size(CGSize(width: room, height: 36))
            }
            let width = sizes.reduce(0) { $0 + $1.width } + CGFloat(sizes.count - 1) * Self.spacing
            var x = max(left, min(bounds.midX - width / 2, right - width))
            for (index, size) in zip(principal, sizes) {
                frames[index] = CGRect(x: x, y: rowTop + (44 - size.height) / 2, width: size.width, height: size.height)
                x += size.width + Self.spacing
            }
        }

        // Spacers cut the bottom items into runs, each with a shape of its own.
        var runs: [[Int]] = [[]]
        for index in bottom {
            if items[index].input.view is Spacer { runs.append([]) } else { runs[runs.count - 1].append(index) }
        }
        func cells(_ run: [Int]) -> [Cell] {
            run.map { Self.cell(items, $0, side: run, width: bounds.width, bottom: true) }
        }
        func width(_ cells: [Cell]) -> CGFloat {
            cells.reduce(0) { $0 + $1.width } + CGFloat(max(0, cells.count - 1)) * Self.bottomSpacing
        }
        func lay(_ cells: [Cell], from start: CGFloat) {
            var x = start
            var placed: [(Cell, CGFloat)] = []
            for cell in cells {
                place(cell, x: x, top: bottomTop, height: ToolbarMetrics.bottomHeight)
                placed.append((cell, x))
                x += cell.width + Self.bottomSpacing
            }
            let added = shape(placed, top: bottomTop, height: ToolbarMetrics.bottomHeight)
            if !added.isNull { bottomShapes.append(added) }
        }
        let measured = runs.map(cells)
        let free = max(0, bounds.width - 2 * Self.bottomEdge - measured.reduce(0) { $0 + width($1) })
        if measured.count > 1 {
            var x = bounds.minX + Self.bottomEdge
            for (index, run) in measured.enumerated() {
                // The middle one of three runs stands in the middle of the bar, clear of the other two.
                if measured.count == 3 && index == 1 {
                    let end = bounds.maxX - Self.bottomEdge - width(measured[2])
                    x = max(x, min(bounds.midX - width(run) / 2, end - width(run)))
                } else if measured.count == 3 && index == 2 {
                    x = max(x, bounds.maxX - Self.bottomEdge - width(run))
                }
                lay(run, from: x)
                x += width(run) + (measured.count == 3 ? 0 : free / CGFloat(measured.count - 1))
            }
        } else {
            // Beside a status view, which takes the middle, the actions start at the leading end.
            lay(measured[0], from: status.isEmpty ? bounds.midX - width(measured[0]) / 2 : bounds.minX + Self.bottomEdge)
        }
        if !status.isEmpty {
            let middle = cells(status)
            lay(middle, from: bounds.midX - width(middle) / 2)
        }
    }

    /// The overflow button of secondary actions, which opens no menu on the target.
    func overflowRegion(node: ViewNode) -> ViewEngine.TapRegion? {
        overflow.map {
            ViewEngine.TapRegion(node: ObjectIdentifier(node), rect: $0, count: 1,
                                 action: .button { nashiUnimplemented("ToolbarItemPlacement.secondaryAction") })
        }
    }
}

/// The views of one stack's or one unattached toolbar's bars that hold items.
@MainActor internal final class ToolbarViews {
    var items: [ObjectIdentifier: NavigationToolbarHostingView] = [:]
    let bottom = ToolbarBottomView(frame: .zero)
    let background = ToolbarBackgroundView(frame: .zero)
    private var shapes: [NavigationButtonShapeView] = []
    private let overflow = ToolbarOverflowView(frame: .zero)

    func remove() {
        bottom.removeFromSuperview()
        background.removeFromSuperview()
    }

    /// The color an app gives the navigation bar's background, under the bar and up to the screen's top.
    func showsBackground(_ scope: ToolbarScope, mount: NavigationMount, frame: CGRect, shown: Bool,
                         environment: EnvironmentValues, host: UIView) {
        background.removeFromSuperview()
        // The simulator draws no such color on a tab bar or a bottom toolbar.
        let visibility = scope.backgroundVisibility[.navigation]
        guard let style = scope.backgroundStyle[.navigation], shown, visibility != .hidden,
              visibility == .visible || Self.hasScrolled(mount.controller.view) else { return }
        guard let color = style as? Color else { nashiUnimplemented("View.toolbarBackground(_:for:)") }
        let parent: UIView = mount.controller.view
        background.isUserInteractionEnabled = false
        background.backgroundColor = environment.resolved(color.uiColor)
        background.frame = parent.convert(frame, from: host.window)
        parent.insertSubview(background, belowSubview: mount.bar)
        // The color takes the place of the fade over scrolled content.
        mount.bar.showScrolledContent(nil)
    }

    private static func hasScrolled(_ view: UIView) -> Bool {
        if let scroll = view as? UIScrollView, scroll.contentOffset.y > -scroll.adjustedContentInset.top + 0.5 { return true }
        return view.subviews.contains { hasScrolled($0) }
    }

    func hosting(_ identity: ObjectIdentifier, in parent: UIView) -> NavigationToolbarHostingView {
        let view = items[identity] ?? NavigationToolbarHostingView(frame: .zero)
        items[identity] = view
        view.isUserInteractionEnabled = false
        if view.superview !== parent { parent.addSubview(view) }
        return view
    }

    func keepOnly(_ identities: Set<ObjectIdentifier>) {
        for (key, view) in items where !identities.contains(key) { view.removeFromSuperview() }
        items = items.filter { identities.contains($0.key) }
    }

    /// The overflow button's mark, from the adopted icon set.
    func showsOverflow(_ frame: CGRect?, in bar: UIView, tint: UIColor) {
        overflow.removeFromSuperview()
        guard let frame else { return }
        overflow.image = UIImage(systemName: "ellipsis")
        overflow.contentMode = .center
        overflow.tintColor = tint
        overflow.frame = bar.convert(frame, from: nil)
        bar.addSubview(overflow)
    }

    // The shapes behind the bars' items, under their views (NavigationStack memo, "The shape behind a text button").
    func showsShapes(_ frames: [CGRect], top: UIView?, bottomFrames: [CGRect], dark: Bool) {
        for shape in shapes { shape.removeFromSuperview() }
        shapes = []
        func add(_ frames: [CGRect], to parent: UIView) {
            // A bar holds its fade below everything, so the shapes go just under the lowest item.
            let lowest = parent.subviews.first { $0 is NavigationToolbarHostingView }
            for frame in frames {
                let shape = NavigationButtonShapeView(frame: parent.convert(frame, from: nil))
                shape.isUserInteractionEnabled = false
                shape.layer.addSublayer(nashiMakeBarShapeLayer(shape.bounds, dark: dark))
                if let lowest { parent.insertSubview(shape, belowSubview: lowest) } else { parent.addSubview(shape) }
                shapes.append(shape)
            }
        }
        if let top { add(frames, to: top) }
        add(bottomFrames, to: bottom)
    }
}

internal nonisolated struct NavigationToolbarView<Content: View, Items: ToolbarContent>: View, LayoutView {
    let content: Content
    let toolbar: Items
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        engine.withToolbarScope { scope in
            layout(engine: engine, node: node, environment: environment, revision: revision, scope: scope)
        }
    }

    @MainActor private func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int,
                                   scope: ToolbarScope) -> ViewLayout {
        let contentNode = node.child(0)
        node.retiresToolbarLast = engine.navigationScreen != nil
        let mount = node.updateValue as? UnattachedToolbar ?? UnattachedToolbar()
        node.updateValue = mount
        let entries = EvaluationContext.evaluate(on: node) { toolbarEntries(of: toolbar) }
            .filter { !isEmptyToolbarContent($0.view) }
        if let screen = engine.navigationScreen, !screen.legacy, let previous = mount.previous,
           previous.count != entries.count || zip(previous, entries).contains(where: { !equal($0, $1.view) }) {
            contentNode.refreshNavigationContent()
        }
        mount.previous = entries.map(\.view)
        let removalStart = engine.removalPosition
        // Numbered before the content, whose own modifiers come after this one.
        var modifier = 0
        if let screen = engine.navigationScreen {
            modifier = screen.toolbarModifiers
            screen.toolbarModifiers += 1
        }
        let child = engine.build(content, node: contentNode, environment: environment, revision: revision)
        guard !entries.isEmpty, engine.navigationScreen?.defersRootBar != true else {
            mount.views.remove()
            return child
        }
        let contentRemovals = engine.navigationScreen?.isVisible == false ? engine.takeRemovals(from: removalStart) : []
        var itemEnvironment = environment.withoutBadges
        if engine.navigationScreen != nil && environment.colorScheme == .dark { itemEnvironment[DarkBarItemKey.self] = true }
        if engine.navigationScreen != nil { itemEnvironment[BarItemKey.self] = true }
        let items = entries.map { entry in
            let itemNode = node.child(ToolbarItemKey(path: entry.path))
            let layout = engine.build(entry.view, node: itemNode, environment: itemEnvironment, revision: revision)
            let input = NavigationToolbarInput(placement: entry.placement, view: entry.view, node: itemNode,
                                               environment: itemEnvironment, revision: revision)
            return NavigationToolbarLayout(layout: layout, input: input)
        }
        engine.appendRemovals(contentRemovals)
        if let screen = engine.navigationScreen {
            screen.toolbar += items.map { var item = $0; item.modifier = modifier; return item }
            return child
        }
        return mount.layout(child: child, items: items, scope: scope, engine: engine, node: node,
                            environment: environment)
    }
}

/// A toolbar outside every stack: its bottom items stand in a bar of their own, and the others
/// still measure their content and contribute preferences (NavigationStack memo, U7).
@MainActor private final class UnattachedToolbar {
    var previous: [any View]?
    let views = ToolbarViews()

    func layout(child: ViewLayout, items: [NavigationToolbarLayout], scope: ToolbarScope, engine: ViewEngine,
                node: ViewNode, environment: EnvironmentValues) -> ViewLayout {
        let hasBar = !scope.hides(.bottom) && items.contains { $0.isAtBottom && $0.isShown }
        node.removal = { [views] in views.remove() }
        var result = child
        if hasBar {
            result.sizing = { offer in CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height)) }
        }
        result.draw = { [views] rect, _ in
            let shown = hasBar && !HiddenLayout.active && engine.host != nil
            var preferences: Preferences = [:]
            var barFrame = CGRect.zero
            if shown, let host = engine.host {
                let safe = engine.detachedSheetInsets ?? engine.tabInsets ?? host.safeAreaInsets
                let hostFrame = host.convert(host.bounds, to: host.window)
                let contentTop = max(rect.minY, hostFrame.minY + safe.top)
                let contentBottom = max(contentTop, min(rect.maxY, hostFrame.maxY - safe.bottom))
                barFrame = CGRect(x: rect.minX, y: contentBottom - ToolbarMetrics.bottomHeight, width: rect.width,
                                  height: ToolbarMetrics.bottomHeight)
                let region = CGRect(x: rect.minX, y: contentTop, width: rect.width, height: max(0, barFrame.minY - contentTop))
                let oldRegion = engine.navigationRegion
                let interactionBounds = CGRect(x: hostFrame.minX, y: hostFrame.minY, width: hostFrame.width,
                                               height: max(0, barFrame.minY - hostFrame.minY))
                engine.navigationRegion = NavigationRegion(
                    frame: hostFrame,
                    insets: UIEdgeInsets(top: contentTop - hostFrame.minY, left: 0, bottom: hostFrame.maxY - region.maxY, right: 0),
                    hasLargeTitle: false, title: nil, replacesNonScrollingTitle: false, isPushed: false,
                    rowInteractionBounds: oldRegion?.rowInteractionBounds?.intersection(interactionBounds) ?? interactionBounds)
                preferences = child.render(in: placed(child.size(region.size), in: region, alignment: .center, environment: environment))
                engine.navigationRegion = oldRegion
            } else {
                preferences = child.render(in: rect)
            }
            let arrangement = ToolbarArrangement(items, bounds: rect, rowTop: 0, bottomTop: barFrame.minY, hasBack: false)
            var identities: Set<ObjectIdentifier> = []
            if shown, let host = engine.host {
                if views.bottom.superview !== host { host.addSubview(views.bottom) }
                engine.keptViews.append(views.bottom)
                views.bottom.isUserInteractionEnabled = false
                views.bottom.frame = host.convert(barFrame, from: host.window)
                engine.coveringBars.append(views.bottom)
            } else {
                views.remove()
            }
            if !HiddenLayout.active && engine.host != nil { requireNoKeyboardBar(items) }
            let drawingView = engine.drawingView
            for (index, item) in items.enumerated() {
                if shown && item.isAtBottom {
                    let identity = ObjectIdentifier(item.node)
                    identities.insert(identity)
                    let view = views.hosting(identity, in: views.bottom)
                    view.frame = views.bottom.convert(arrangement.frames[index], from: nil)
                    engine.drawingView = view
                    merge(&preferences, item.layout.render(in: arrangement.frames[index]))
                    engine.drawingView = drawingView
                } else {
                    let size = item.layout.size(.zero)
                    let frame = placed(size, in: .zero, alignment: .center, environment: environment)
                    merge(&preferences, HiddenLayout.$active.withValue(true) { item.layout.render(in: frame) })
                }
            }
            views.keepOnly(identities)
            views.showsShapes([], top: nil, bottomFrames: shown ? arrangement.bottomShapes : [],
                              dark: environment.colorScheme == .dark)
            return preferences
        }
        result.finish = { $0 }
        return result
    }
}
