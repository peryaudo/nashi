// SPDX-License-Identifier: Apache-2.0

// Which content a TabView builds, and where: docs/spec/SwiftUI/TabView.md.

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

internal enum TabImage {
    case picture(UIImage)
    case symbol(String)
    case named(String)
}

/// One tab as its declaration gives it, before anything of its content is built.
internal struct TabEntry {
    var tag: Any?
    var includeOptional = true
    var identity: AnyHashable?
    var content: any View
    var title: Text?
    var image: TabImage?
    var badge: Text?
    // The `tabItem` modifiers that were read here, on the way to the content.
    var readTabItems = 0
}

@MainActor internal protocol TabEntrySource {
    var tabEntries: [TabEntry] { get }
}

@MainActor internal func entries(of content: any TabContent) -> [TabEntry] {
    guard let source = content as? any TabEntrySource else { nashiUnimplemented("TabContent.body") }
    return source.tabEntries
}

@MainActor private protocol TabContentHolder {
    var tabEntries: [TabEntry] { get }
}
extension TabContentBuilder.Content: TabContentHolder {
    @MainActor fileprivate var tabEntries: [TabEntry] { entries(of: tabs) }
}

// The views that stand for a modifier of one view, which the traits of that view pass.
@MainActor private protocol TabModifierView {
    var modifiedView: any View { get }
}
extension AppearanceView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension AppearanceEffectView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension BlurLayoutView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension ChangeView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension ContentShapeLayoutView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension EnvironmentValueView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension EnvironmentView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension LayeredLayoutView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension LayoutModifierView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension NavigationDestinationView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension NavigationTitleView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension NavigationToolbarView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension PreferenceObserver: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension PreferenceView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension ReceiveView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension RefreshableView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension StyleLayoutView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension TapLayoutView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension SearchableView: TabModifierView { @MainActor fileprivate var modifiedView: any View { content } }
extension SheetView: TabModifierView { @MainActor fileprivate var modifiedView: any View { presenter } }
extension ModifiedContent: TabModifierView where Content: View, Modifier: ViewModifier {
    @MainActor fileprivate var modifiedView: any View { content }
}

@MainActor internal func readTabLabel(_ label: any View, into entry: inout TabEntry) {
    if let text = label as? Text {
        if entry.title == nil { entry.title = text }
    } else if let image = label as? Image {
        if entry.image == nil { entry.image = .picture(image.image) }
    } else if let container = label as? any ContainerView {
        for child in container.children() { readTabLabel(child.view, into: &entry) }
    } else if let modifier = label as? any TabModifierView {
        readTabLabel(modifier.modifiedView, into: &entry)
    } else if !(label is EmptyView) {
        nashiUnimplemented("View.tabItem(_:)")
    }
}

// The traits the older form puts on a view for the tab view around it.
@MainActor private protocol TabTraitView {
    var traitContent: any View { get }
    func addTrait(to entry: inout TabEntry)
}

extension TagLayoutView: TabTraitView {
    @MainActor fileprivate var traitContent: any View { content }
    @MainActor fileprivate func addTrait(to entry: inout TabEntry) {
        entry.tag = tag as Any
        entry.includeOptional = includeOptional
    }
}

private enum ReadTabItemsKey: EnvironmentKey {
    static var defaultValue: Int? { nil }
}

internal nonisolated struct TabItemView<Content: View, Label: View>: View, LayoutView, TabTraitView {
    let content: Content
    let label: Label
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate var traitContent: any View { content }
    @MainActor fileprivate func addTrait(to entry: inout TabEntry) {
        entry.title = nil
        entry.image = nil
        readTabLabel(label, into: &entry)
        entry.readTabItems += 1
    }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        if let remaining = environment[ReadTabItemsKey.self] {
            // A tab item inside the body of a view of a tab would be lost.
            guard remaining > 0 else { nashiUnimplemented("View.tabItem(_:)") }
            environment[ReadTabItemsKey.self] = remaining - 1
        }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

internal nonisolated struct BadgeView<Content: View>: View, LayoutView, TabTraitView {
    let content: Content
    let badge: Text?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor fileprivate var traitContent: any View { content }
    @MainActor fileprivate func addTrait(to entry: inout TabEntry) { entry.badge = badge }
    // Outside a tab view and a list the modifier shows nothing.
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if engine.isBuildingList && badge != nil { nashiUnimplemented("View.badge(_:)") }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

// The older form: each view is a tab, and a container of views is one tab for each.
@MainActor private func viewEntries(_ view: any View, path: [AnyHashable], inherited: TabEntry) -> [TabEntry] {
    var entry = inherited
    entry.content = view
    var current = view
    var onlyTraits = true
    while true {
        if let trait = current as? any TabTraitView {
            trait.addTrait(to: &entry)
            current = trait.traitContent
        } else if let modifier = current as? any TabModifierView {
            onlyTraits = false
            current = modifier.modifiedView
        } else {
            break
        }
    }
    if onlyTraits, let container = current as? any ContainerView {
        return container.children().flatMap { child in
            var inner = entry
            if container.discoversChildrenBeforeLayout && inner.tag == nil { inner.tag = child.key.base }
            return viewEntries(child.view, path: path + [child.key], inherited: inner)
        }
    }
    entry.identity = AnyHashable(path)
    return [entry]
}

private protocol TabOptionalSelection {
    static var tabWrappedType: Any.Type { get }
}
extension Optional: TabOptionalSelection {
    static var tabWrappedType: Any.Type { Wrapped.self }
}

extension TabEntry {
    /// The value this tab writes to a selection of type `Selection`; nil when its tag is of another type.
    func value<Selection: Hashable>(as type: Selection.Type) -> Selection? {
        guard let tag else { return nil }
        let tagType = Swift.type(of: tag)
        if tagType == Selection.self { return tag as? Selection }
        if let optional = Selection.self as? any TabOptionalSelection.Type, tagType == optional.tabWrappedType {
            return tag as? Selection
        }
        return nil
    }

    // Memo, "Mounting and selection": a tag answers the selection as an optional, so a value tagged
    // without the optional form matches no selection that is not itself optional.
    func matches<Selection: Hashable>(_ selection: Selection) -> Bool {
        guard let tag, value(as: Selection.self) == selection else { return false }
        if Selection.self is any TabOptionalSelection.Type { return includeOptional || Swift.type(of: tag) == Selection.self }
        return includeOptional || Swift.type(of: tag) == Selection?.self
    }
}

private struct TabKey: Hashable {
    let identity: AnyHashable
}

@MainActor private final class TabMount {
    // The revision each tab's content was last built with.
    var built: [TabKey: Int] = [:]
    var shown: TabKey?
    var selected: TabKey?
    let bar = TabBarMount()
}

// A content that is not shown keeps its state and its navigation, but not its place on the screen.
@MainActor private func hideNavigation(under node: ViewNode) {
    if let mount = node.updateValue as? NavigationMount {
        mount.controller.viewIfLoaded?.removeFromSuperview()
        mount.automaticContainer?.removeFromSuperview()
    }
    for child in node.orderedChildren { hideNavigation(under: child) }
}

extension TabView: LayoutView {
    @MainActor private func tabEntries() -> [(key: TabKey, entry: TabEntry)] {
        let found = (content as? any TabContentHolder)?.tabEntries
            ?? viewEntries(content, path: [], inherited: TabEntry(content: content))
        var seen: Set<AnyHashable> = []
        return found.enumerated().map { index, entry in
            var identity = entry.identity ?? AnyHashable([AnyHashable(index)])
            if !seen.insert(identity).inserted { identity = AnyHashable([identity, AnyHashable(index)]) }
            return (TabKey(identity: identity), entry)
        }
    }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireNoTint(environment)
        let mount = (node.updateValue as? TabMount) ?? TabMount()
        node.updateValue = mount
        node.removal = { mount.bar.remove() }
        let tabs = EvaluationContext.evaluate(on: node) { tabEntries() }
        let selected: Int
        if let selection {
            let value = EvaluationContext.evaluate(on: node) { selection.wrappedValue }
            selected = tabs.firstIndex { $0.entry.matches(value) } ?? 0
        } else {
            selected = tabs.firstIndex { $0.key == mount.selected } ?? 0
        }
        func build(_ index: Int) -> ViewLayout {
            let tab = tabs[index]
            var environment = environment
            environment[ReadTabItemsKey.self] = tab.entry.readTabItems
            mount.built[tab.key] = revision
            return engine.build(tab.entry.content, node: node.child(tab.key), environment: environment, revision: revision)
        }
        var shownLayout: ViewLayout?
        for index in tabs.indices {
            let key = tabs[index].key
            let child = node.child(key)
            if index == selected {
                shownLayout = build(index)
            } else if engine.isRendering, let last = mount.built[key], last != revision {
                // A tab shown before takes new input while it is hidden; its own changes wait.
                let screen = engine.navigationScreen
                let hidden = NavigationScreen()
                hidden.isVisible = false
                engine.navigationScreen = hidden
                _ = build(index)
                engine.navigationScreen = screen
                hideNavigation(under: child)
            }
        }
        if engine.isRendering {
            let shown = tabs.indices.contains(selected) ? tabs[selected].key : nil
            if let old = mount.shown, old != shown, tabs.contains(where: { $0.key == old }) {
                let oldNode = node.child(old)
                oldNode.leaveListViewport()
                hideNavigation(under: oldNode)
            }
            mount.shown = shown
            mount.built = mount.built.filter { key, _ in tabs.contains { $0.key == key } }
        }
        let items = tabs.map { TabBarItem($0.entry, environment: environment) }
        let selection = selection
        let actions: [@MainActor () -> Void] = tabs.map { tab in
            { [weak engine, weak node] in
                if let selection {
                    guard let value = tab.entry.value(as: SelectionValue.self) else { return }
                    selection.wrappedValue = value
                } else {
                    mount.selected = tab.key
                }
                node?.invalidate()
                engine?.invalidate()
            }
        }
        let targets = tabs.map { ObjectIdentifier(node.child($0.key)) }
        let layout = shownLayout
        return ViewLayout(count: 1, sizing: { offer in
            CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
        }, draw: { rect, _ in
            guard let host = engine.host else { return layout?.render(in: rect) ?? [:] }
            let safe = engine.detachedSheetInsets ?? engine.tabInsets ?? host.safeAreaInsets
            let hostFrame = host.convert(host.bounds, to: host.window)
            let safeTop = hostFrame.minY + safe.top
            let safeBottom = hostFrame.maxY - safe.bottom
            let frameTop = rect.minY <= safeTop ? min(rect.minY, hostFrame.minY) : rect.minY
            let frameBottom = rect.maxY >= safeBottom ? max(rect.maxY, hostFrame.maxY) : rect.maxY
            let contentTop = max(rect.minY, safeTop)
            let barTop = max(contentTop, min(rect.maxY, safeBottom) - TabBarMount.contentInset)
            let region = CGRect(x: rect.minX, y: contentTop, width: rect.width, height: barTop - contentTop)
            var preferences: Preferences = [:]
            if let layout {
                let oldRegion = engine.navigationRegion
                let oldInsets = engine.tabInsets
                engine.navigationRegion = NavigationRegion(
                    frame: CGRect(x: rect.minX, y: frameTop, width: rect.width, height: frameBottom - frameTop),
                    insets: UIEdgeInsets(top: contentTop - frameTop, left: 0, bottom: frameBottom - barTop, right: 0),
                    hasLargeTitle: false, title: nil, replacesNonScrollingTitle: false, isPushed: false)
                engine.tabInsets = UIEdgeInsets(top: contentTop - hostFrame.minY, left: 0, bottom: hostFrame.maxY - barTop, right: 0)
                preferences = layout.render(in: placed(layout.size(region.size), in: region, alignment: .center, environment: environment))
                engine.navigationRegion = oldRegion
                engine.tabInsets = oldInsets
            }
            if !HiddenLayout.active {
                let frames = mount.bar.show(items, selected: selected, top: barTop, in: rect, engine: engine,
                                            environment: environment, actions: actions)
                if environment.isEnabled {
                    engine.tapRegions.insert(contentsOf: zip(zip(targets, frames), actions).map { target, action in
                        ViewEngine.TapRegion(node: target.0, rect: target.1, count: 1, action: .button(action))
                    }, at: 0)
                }
            }
            return preferences
        })
    }
}
