// SPDX-License-Identifier: Apache-2.0

// What the toolbars ask of a navigation stack and a tab view: docs/spec/SwiftUI/Toolbars.md.

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

// Internal Swift ABI entry point defined in UIKit/UINavigationController+HostedBar.swift.
@_silgen_name("_NashiSetHostedNavigationBarHidden")
@MainActor
private func nashiSetHostedNavigationBarHidden(_ controller: UINavigationController, _ hidden: Bool)

/// Traps for a `keyboard` item while a keyboard is up: the target has no keyboard toolbar.
@MainActor internal func requireNoKeyboardBar(_ items: [NavigationToolbarLayout]) {
    if nashiKeyboardIsUp() && items.contains(where: { $0.placement == .keyboard }) {
        nashiUnimplemented("ToolbarItemPlacement.keyboard")
    }
}

/// What the screens of a stack ask of its bars, the visible screen being the last.
@MainActor internal struct StackBars {
    let largeTitle: Bool
    let height: CGFloat
    /// A screen with nothing for the navigation bar has it hidden, as one that asks for that.
    let isHidden: Bool
    let hasPrincipal: Bool
    let hasBottomBar: Bool
    var bottomInset: CGFloat { hasBottomBar ? ToolbarMetrics.bottomInset : 0 }

    init(_ screens: [NavigationScreen], compactHeight: Bool, outer: ToolbarScope?) {
        let screen = screens.last!
        let hasTitle = !(screen.title ?? "").isEmpty
        // A screen that asks for no mode, or for the automatic one, takes the mode of the screen before it.
        let titleMode = screens.reduce(NavigationBarItem.TitleDisplayMode.automatic) { mode, screen in
            switch screen.bars.titleMode {
            case .inline: .inline
            case .large: .large
            case .automatic, nil: mode
            }
        }
        let hides = screen.bars.hides(.navigation)
        // A principal view makes room for a large title as a title does.
        hasPrincipal = screen.toolbar.contains { $0.placement == .principal }
        largeTitle = !compactHeight && !hides && titleMode != .inline
            && (titleMode == .large || screen.defersRootBar || hasPrincipal
                || (hasTitle && !(screens[0].title ?? "").isEmpty))
        // The visible screen's word on the tab bar goes to the tab view around the stack.
        if let tab = screen.bars.visibility[.tab], outer?.visibility[.tab] == nil { outer?.visibility[.tab] = tab }
        // A presented search hides the bar.
        let presentsSearch = screen.search?.session.active == true
        let shows = hasTitle || screens.count > 1 || screen.toolbar.contains { $0.isAtTop } || screen.search != nil
            || screen.bars.visibility[.navigation] == .visible
        height = presentsSearch || hides ? 0 : largeTitle ? 106 : (shows ? 54 : 0)
        isHidden = hides || (height == 0 && !presentsSearch)
        hasBottomBar = !screen.bars.hides(.bottom) && screen.toolbar.contains { $0.isAtBottom && $0.isShown }
    }
}

extension ViewEngine {
    /// Builds with a scope for what the modifiers ask of the bars, one of its own where no screen or
    /// tab has one: it serves the toolbars outside them.
    func withToolbarScope<Result>(_ build: (ToolbarScope) -> Result) -> Result {
        let outer = toolbarScope
        let scope = outer ?? ToolbarScope()
        toolbarScope = scope
        defer { toolbarScope = outer }
        return build(scope)
    }

    /// Forgets what a screen's content asked of its bars before the screen is built again.
    func restartToolbar(of screen: NavigationScreen) {
        screen.toolbar.removeAll()
        screen.bars = ToolbarScope()
        toolbarScope = screen.bars
    }
}

extension NavigationHostingBar {
    /// A principal view takes the inline title's place.
    func hidesTitle(_ label: UILabel) -> Bool { hidesInlineTitle && label.font.pointSize == 17 }
}

extension NavigationMount {
    func hidesHostedBar(_ bars: StackBars) {
        nashiSetHostedNavigationBarHidden(controller, bars.isHidden)
        bar.hidesInlineTitle = bars.hasPrincipal
    }

    /// Draws the toolbar items of the visible screen, measures those of the others, and gives
    /// what all of them contribute, with the preferences of the screens they belong to.
    func renderToolbars(_ screens: [NavigationScreen], keys: [AnyHashable], bars: StackBars, rect: CGRect,
                        frame: CGRect, hostFrame: CGRect, barFrame: CGRect, contentBottom: CGFloat,
                        engine: ViewEngine, node: ViewNode, environment: EnvironmentValues) -> Preferences {
        let drawingView = engine.drawingView
        let screen = screens.last!
        let barHeight = bars.height
        var result: Preferences = [:]
        var visibleToolbarIDs: Set<ObjectIdentifier> = []
        var topShapes: [CGRect] = []
        var bottomShapes: [CGRect] = []
        var overflow: CGRect?
        if bars.hasBottomBar, !HiddenLayout.active, let host = engine.host {
            toolbarViews.bottom.frame = controller.view.convert(
                CGRect(x: frame.minX, y: contentBottom - ToolbarMetrics.bottomRise, width: frame.width,
                       height: ToolbarMetrics.bottomHeight), from: host.window)
            engine.coveringBars.append(toolbarViews.bottom)
        }
        for (index, key) in keys.enumerated() {
            if let value = preferences[key] { merge(&result, value) }
            let onTop = index == keys.count - 1
            let items = screens[index].toolbar
            if items.isEmpty { continue }
            let arrangement = ToolbarArrangement(items, bounds: rect, rowTop: onTop && barHeight > 0 ? barFrame.minY : 0,
                                                 bottomTop: contentBottom - ToolbarMetrics.bottomRise,
                                                 hasBack: index > 0)
            engine.navigationScreen = screens[index]
            for (item, frame) in zip(items, arrangement.frames) {
                let layout = item.layout
                // The items of a hidden navigation bar are not drawn at all.
                if onTop && item.isAtTop && barHeight == 0 && item.placement != .secondaryAction { continue }
                let shown = onTop && (item.isAtTop ? barHeight > 0 && item.placement != .secondaryAction
                                      : item.isAtBottom && bars.hasBottomBar && !(item.input.view is Spacer))
                if shown, !HiddenLayout.active, let host = engine.host {
                    let identity = ObjectIdentifier(item.node)
                    visibleToolbarIDs.insert(identity)
                    let parent: UIView = item.isAtTop ? bar : toolbarViews.bottom
                    if item.isAtBottom && parent.superview !== controller.view {
                        parent.isUserInteractionEnabled = false
                        parent.tintColor = environment.tintColor
                        controller.view.addSubview(parent)
                    }
                    let itemView = toolbarViews.hosting(identity, in: parent)
                    itemView.frame = parent.convert(frame, from: host.window)
                    engine.drawingView = itemView
                    merge(&result, layout.render(in: frame))
                    engine.drawingView = drawingView
                } else {
                    let hiddenFrame = onTop && item.isAtBottom
                        ? CGRect(x: -frame.width / 2, y: -frame.height / 2, width: frame.width, height: frame.height) : frame
                    let render = { HiddenLayout.$active.withValue(true) { layout.render(in: hiddenFrame) } }
                    let value = index == 0 || presentedScreens.contains(key) ? render() : engine.measureUnpresentedScreen(render)
                    merge(&result, value)
                }
            }
            if onTop && !HiddenLayout.active {
                if barHeight > 0 {
                    topShapes = arrangement.topShapes
                    overflow = arrangement.overflow
                    if let region = arrangement.overflowRegion(node: node) { engine.tapRegions.append(region) }
                }
                if bars.hasBottomBar { bottomShapes = arrangement.bottomShapes }
            }
        }
        if !bars.hasBottomBar { toolbarViews.bottom.removeFromSuperview() }
        for (key, items) in previousToolbars where !keys.contains(key) {
            let departing = NavigationScreen()
            departing.isVisible = false
            engine.navigationScreen = departing
            engine.measureDepartingToolbar {
                for item in items {
                    let layout = engine.build(item.view, node: item.node, environment: item.environment, revision: item.revision)
                    let size = layout.size(CGSize(width: rect.width, height: 36))
                    _ = HiddenLayout.$active.withValue(true) {
                        layout.render(in: placed(size, in: .zero, alignment: .center, environment: environment))
                    }
                }
            }
        }
        previousToolbars = Dictionary(uniqueKeysWithValues: zip(keys, screens.map { $0.toolbar.map(\.input) }))
        toolbarViews.keepOnly(visibleToolbarIDs)
        if let host = engine.host, !HiddenLayout.active {
            toolbarViews.showsOverflow(overflow, in: bar, tint: environment.tintColor ?? .label)
            toolbarViews.showsShapes(topShapes, top: bar, bottomFrames: bottomShapes,
                                     dark: environment.colorScheme == .dark)
            toolbarViews.showsBackground(
                screen.bars, mount: self,
                frame: CGRect(x: barFrame.minX, y: hostFrame.minY, width: barFrame.width, height: barFrame.maxY - hostFrame.minY),
                shown: barHeight > 0, environment: environment, host: host)
            requireNoKeyboardBar(screen.toolbar)
        }
        return result
    }
}

/// What a tab view's content asks of the bars, from the build of its tabs to the end of its layout.
@MainActor internal struct TabToolbars {
    private let engine: ViewEngine
    private let outer: ToolbarScope?
    private let bars = ToolbarScope()

    init(_ engine: ViewEngine) {
        self.engine = engine
        outer = engine.toolbarScope
    }

    /// Only the selected tab's content has a say.
    func enter(selected: Bool) { engine.toolbarScope = selected ? bars : ToolbarScope() }

    func finish() {
        if let outer { bars.pass(to: outer) }
        engine.toolbarScope = outer
    }

    var hidesTabBar: Bool { bars.hides(.tab) }
    var tabBarInset: CGFloat { hidesTabBar ? 0 : TabBarMount.contentInset }

    /// Under a stack's bar the content keeps the bar in its safe area.
    func top(under region: NavigationRegion?, rect: CGRect, reach: CGRect) -> CGFloat {
        region.flatMap { rect.minY == $0.frame.minY + $0.insets.top ? $0.frame.minY : nil } ?? reach.minY
    }
}
