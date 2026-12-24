// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

// Screens retain identity at their path position when values of the same type change.
// Registrations come from the screens at and below that position (memo D8-D9, N7).
internal nonisolated enum NavigationTarget {
    case value(NavigationElement)
    case destination(AnyView)
}

@MainActor internal struct NavigationRegistration {
    let owner: ObjectIdentifier
    let revision: Int
    let make: (NavigationElement) -> any View
}

private protocol NavigationToolbarButton {}
extension Button: NavigationToolbarButton {}

@MainActor internal struct NavigationToolbarInput {
    let view: any View
    let node: ViewNode
    let environment: EnvironmentValues
    let revision: Int

    // Whether the label is evaluated again when it moves into the bar's host.
    var reevaluatesLabel: Bool { view is any NavigationToolbarButton }

    // A text alone in the bar stands 14 points inside the shape behind it, the label of another button
    // 10, an image and what is no button 4 (NavigationStack memo, "The shape behind a text button").
    func measure(_ layout: ViewLayout, width: CGFloat, alone: Bool) -> (size: CGSize, capsuleWidth: CGFloat) {
        let inset: CGFloat = layout.barButton.map { $0.isImage ? 4 : alone && $0.isText ? 14 : 10 } ?? 4
        let size = layout.size(CGSize(width: max(0, width - 32 - 2 * inset), height: 36))
        return (size, max(44, size.width + 2 * inset))
    }
}

@MainActor internal struct NavigationToolbarLayout {
    let layout: ViewLayout
    let input: NavigationToolbarInput
    var node: ViewNode { input.node }
}

@MainActor internal final class NavigationScreen {
    var isPushed = false
    var title: String?
    var defersRootBar = false
    var legacy = false
    var search: SearchConfiguration?
    var hasUnrealizedList = false
    var defersSearchRowPresentation = false
    var refreshesList = false
    var isVisible = true
    var hasLink = false
    var registrations: [ObjectIdentifier: NavigationRegistration] = [:]
    var toolbar: [NavigationToolbarLayout] = []
    var hasToolbarItem: Bool { toolbar.contains { $0.layout.count > 0 } }
}

internal enum RefreshHandlerKey: EnvironmentKey {
    static var defaultValue: (@Sendable () async -> Void)? { nil }
}

internal nonisolated struct RefreshableView<Content: View>: View, LayoutView {
    let content: Content
    let action: @Sendable () async -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        environment[RefreshHandlerKey.self] = action
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

internal struct NavigationRegion {
    let frame: CGRect
    let insets: UIEdgeInsets
    let hasLargeTitle: Bool
    let title: String?
    let replacesNonScrollingTitle: Bool
    let isPushed: Bool
}

internal struct NavigationScreenGeometry {
    let offer: CGSize
    let contentFrame: CGRect
    let safeRegion: NavigationRegion
}

internal struct NavigationScreenIdentity: Hashable {
    let position: Int
    let type: ObjectIdentifier
}

@MainActor private final class NavigationHostingContentView: UIView {}
// The oracle's tree holds private views of the capsule's size around a bar's items.
@MainActor internal final class NavigationButtonShapeView: UIView {}
@MainActor internal final class NavigationToolbarHostingView: UIView {}

// Internal Swift ABI entry points defined in UIKit/UIView.swift.
@_silgen_name("_NashiKeyboardFrame")
@MainActor
internal func nashiKeyboardFrame() -> CGRect

@_silgen_name("_NashiKeyboardIsUp")
@MainActor
internal func nashiKeyboardIsUp() -> Bool

// Internal Swift ABI entry points defined in UIKit's navigation implementation.
@_silgen_name("_NashiMakeBarShapeLayer")
@MainActor
internal func nashiMakeBarShapeLayer(_ frame: CGRect, dark: Bool) -> CALayer

@_silgen_name("_NashiSetLayerMaterialEdge")
internal func nashiSetLayerMaterialEdge(_ layer: CALayer)

@_silgen_name("_NashiMakeNavigationLabel")
@MainActor
internal func nashiMakeNavigationLabel(_ frame: CGRect) -> UILabel

@_silgen_name("_NashiMakeSearchLabel")
@MainActor
internal func nashiMakeSearchLabel(_ frame: CGRect) -> UILabel

@_silgen_name("_NashiSetFieldContentHosted")
@MainActor
internal func nashiSetFieldContentHosted(_ field: UITextField)

@_silgen_name("_NashiSetSearchLabelShowsQuery")
@MainActor
internal func nashiSetSearchLabelShowsQuery(_ label: UILabel, _ showsQuery: Bool)

@_silgen_name("_NashiMakeRefreshStatusLabel")
@MainActor
private func nashiMakeRefreshStatusLabel(_ frame: CGRect) -> UILabel

@_silgen_name("_NashiMakeHostedNavigationController")
@MainActor
private func nashiMakeHostedNavigationController(_ bar: UINavigationBar) -> UINavigationController

@MainActor private final class NavigationHostingController: UIViewController {
    override func loadView() { view = NavigationHostingContentView(frame: .zero) }
}

@MainActor private final class RefreshIndicatorContent: UIView {}

@MainActor internal final class HostedRefreshControl: UIRefreshControl {}

@MainActor internal final class RefreshIndicatorPresentation {
    let view = UIView(frame: .zero)
    let control = HostedRefreshControl(frame: .zero)
    private let inactiveContent = RefreshIndicatorContent(frame: .zero)
    private let activity = UIView(frame: .zero)
    private let status = nashiMakeRefreshStatusLabel(.zero)

    init() {
        view.addSubview(control)
        control.addSubview(inactiveContent)
        control.isHidden = true
        inactiveContent.addSubview(activity)
        inactiveContent.addSubview(status)
        status.backgroundColor = .clear
        status.font = .systemFont(ofSize: 12)
        status.text = nil
    }

    func layout(width: CGFloat, y: CGFloat) {
        view.frame = CGRect(x: 0, y: y, width: width, height: 60)
        control.frame = view.bounds
        inactiveContent.frame = control.bounds
        activity.frame = CGRect(x: (width - 100) / 2, y: -20, width: 100, height: 100)
        status.frame = CGRect(x: 10, y: CGFloat(146) / 3, width: max(0, width - 20), height: 0)
    }
}

@MainActor internal final class NavigationHostingBar: UINavigationBar {
    var presentsScrollingTitle = false
    var retainsEmptyTitle = false
    private var emptyTitle: UILabel?
    private weak var hostedRefreshControl: UIView?
    private var scrolledContent: (collapsed: Bool, ground: UIColor)?
    private let fade = NavigationBarFade(frame: .zero)

    // The look over scrolled content is the target's own (NavigationStack memo, "The bar over scrolled content").
    func showScrolledContent(_ content: (collapsed: Bool, ground: UIColor)?) {
        guard scrolledContent != nil || content != nil else { return }
        scrolledContent = content
        setNeedsLayout()
    }

    func installRefreshControl(_ control: UIView?) {
        if hostedRefreshControl !== control { hostedRefreshControl?.removeFromSuperview() }
        hostedRefreshControl = control
        if let control { insertSubview(control, at: 0) }
    }

    override func layoutSubviews() {
        emptyTitle?.removeFromSuperview()
        emptyTitle = nil
        super.layoutSubviews()
        fade.removeFromSuperview()
        if let scrolledContent {
            let above = window.map { max(0, convert(bounds, to: $0).minY) } ?? 0
            // Under an expanded title only the large title is this high, and it stays clear.
            fade.show(scrolledContent.ground, above: above, reach: scrolledContent.collapsed ? 64 : 0, width: bounds.width)
            insertSubview(fade, at: 0)
        }
        let collapsed = scrolledContent?.collapsed ?? false
        func updateLabels(_ view: UIView) {
            for subview in view.subviews {
                if let label = subview as? UILabel {
                    if presentsScrollingTitle && label.font.pointSize == 34 {
                        label.removeFromSuperview()
                    } else if label.font.pointSize == 34, let window {
                        // Respect the screen margin when the enclosing stack is already inset (G9).
                        let inset = max(0, convert(bounds, to: window).minX - window.bounds.minX)
                        label.frame.origin.x -= min(label.frame.minX, inset)
                    } else if label.font.pointSize == 17 && collapsed, let container = label.superview,
                              container.alpha == 0 {
                        // The inline title of a collapsed bar stands where an inline bar has it.
                        container.alpha = 1
                        container.frame.origin.y -= 15
                    }
                } else { updateLabels(subview) }
            }
        }
        updateLabels(self)
        if retainsEmptyTitle {
            let label = nashiMakeNavigationLabel(.zero)
            label.font = .systemFont(ofSize: 17)
            label.isHidden = true
            addSubview(label)
            emptyTitle = label
        }
    }
}

// The ground's color over what scrolls under the bar, thinning downward to nothing.
@MainActor private final class NavigationBarFade: UIView {
    private var ground = UIColor.clear
    private var above: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.isOpaque = false
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationBarFade.init(coder:)") }

    /// `above` is the height of the screen over the bar, which the fade covers too.
    /// `reach` is how far below the bar's top the fade goes.
    func show(_ ground: UIColor, above: CGFloat, reach: CGFloat, width: CGFloat) {
        let frame = CGRect(x: 0, y: -above, width: width, height: above + reach)
        guard ground != self.ground || above != self.above || frame != self.frame else { return }
        self.ground = ground
        self.above = above
        self.frame = frame
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        let collapsed = bounds.height > above
        let alphas: [CGFloat] = collapsed ? [1, 0.92, 0] : [1, 0]
        let colors = alphas.map { ground.withAlphaComponent($0).cgColor }
        let locations: [CGFloat] = collapsed ? [0, (above + 40) / bounds.height, 1] : [0, 1]
        guard let context = UIGraphicsGetCurrentContext(),
              let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: locations)
        else { nashiUnimplemented("NavigationBarFade.draw(_:)") }
        context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: bounds.height), options: [])
    }
}

@MainActor internal final class NavigationMount {
    var scrolledContent: (collapsed: Bool, ground: UIColor)?
    var path = NavigationPath()
    var elementType: ObjectIdentifier?
    var pushed: [AnyView] = []
    var binding: Binding<NavigationPath>?
    var registrations: [ObjectIdentifier: NavigationRegistration] = [:]
    var destinations: [NavigationScreenIdentity: (element: NavigationElement, owner: ObjectIdentifier?, revision: Int, view: any View)] = [:]
    weak var node: ViewNode?
    let bar = NavigationHostingBar(frame: .zero)
    lazy var controller = nashiMakeHostedNavigationController(bar)
    var automaticContainer: UIView?
    var controllers: [AnyHashable: UIViewController] = [:]
    var preferences: [AnyHashable: Preferences] = [:]
    var didInstall = false
    var initialRevision: Int?
    var visibleScreen: AnyHashable?
    // Counts the changes of the visible screen: what was seen before one says nothing after it.
    var presentation = 0
    var presentsRootScreen: Bool { visibleScreen == AnyHashable(0) }
    var fieldAwaitingItem: Int?
    var fieldBesideItem: Int?
    var screensWithItem: Set<AnyHashable> = []
    var screenRevisions: [AnyHashable: Int] = [:]
    var screenGeometry: [AnyHashable: NavigationScreenGeometry] = [:]
    var presentedScreens: Set<AnyHashable> = []
    var toolbarViews: [ObjectIdentifier: NavigationToolbarHostingView] = [:]
    private var buttonShape: NavigationButtonShapeView?

    // The one shape behind the bar's buttons, under their views (NavigationStack memo, "The shape behind a text button").
    func showsItemShape(_ frame: CGRect?, dark: Bool) {
        buttonShape?.removeFromSuperview()
        buttonShape = nil
        guard let frame, let lowest = bar.subviews.first(where: { $0 is NavigationToolbarHostingView }) else { return }
        let shape = NavigationButtonShapeView(frame: frame)
        shape.isUserInteractionEnabled = false
        shape.layer.addSublayer(nashiMakeBarShapeLayer(shape.bounds, dark: dark))
        bar.insertSubview(shape, belowSubview: lowest)
        buttonShape = shape
    }
    var previousToolbars: [AnyHashable: [NavigationToolbarInput]] = [:]
    var lastRenderedPath = NavigationPath()
    let searchView = NavigationSearchRegion(frame: .zero)
    var presentedPathCount = 0
    // A screen reads the app's accessibility writes until the turn after it is installed.
    private var installedScreens: Set<AnyHashable> = []
    private var newScreens: Set<AnyHashable> = []

    func holdsAccessibilityWrites(of key: AnyHashable, environment: EnvironmentValues, engine: ViewEngine) -> Bool {
        if installedScreens.insert(key).inserted && environment.servesAccessibilityClient {
            newScreens.insert(key)
            RunLoop.main.perform { [weak self, weak engine] in
                MainActor.assumeIsolated {
                    self?.newScreens.removeAll()
                    engine?.invalidate()
                }
            }
        }
        return newScreens.contains(key)
    }
    func forgetScreens(except keys: [AnyHashable]) { installedScreens.formIntersection(keys) }

    func activate(_ target: NavigationTarget) {
        switch target {
        case .value(let element):
            guard registrations[element.type] != nil, elementType == nil || elementType == element.type else { return }
            var next = path
            next.elements.append(element)
            pushed.removeAll()
            path = next
            presentedPathCount = next.count
            binding?.wrappedValue = next
        case .destination(let destination): pushed.append(destination)
        }
        node?.invalidate()
    }
    func back() {
        if !pushed.isEmpty { pushed.removeLast() }
        else if !path.isEmpty {
            path.removeLast(min(path.count, max(1, path.count - presentedPathCount + 1)))
            presentedPathCount = path.count
            binding?.wrappedValue = path
        }
        node?.invalidate()
    }
}

internal nonisolated struct NavigationTitleView<Content: View>: View, LayoutView {
    let content: Content
    let title: Text
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let title = title.resolvedContent(in: environment)
        let contentNode = node.child(0)
        if let screen = engine.navigationScreen, !screen.legacy, let previous = node.updateValue as? String, previous != title {
            contentNode.refreshNavigationContent()
        }
        node.updateValue = title
        let child = engine.build(content, node: contentNode, environment: environment, revision: revision)
        if engine.navigationScreen?.defersRootBar == false, engine.navigationScreen?.title == nil { engine.navigationScreen?.title = title }
        return child
    }
}

internal nonisolated struct NavigationDestinationView<Content: View, Data: Hashable, Destination: View>: View, LayoutView {
    let content: Content
    let destination: (Data) -> Destination
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let key = ObjectIdentifier(Data.self)
        if !engine.isBuildingList, engine.navigationScreen?.registrations[key] == nil {
            if node.inputRevision != revision || node.updateValue == nil {
                if let previous = node.updateValue as? (Data) -> Destination, equal(previous, destination) {
                    // Keep the registration identity when its closure has not changed.
                } else { node.bodyRevision = engine.nextRevision() }
                node.updateValue = destination
                node.inputRevision = revision
            }
            engine.navigationScreen?.registrations[key] = NavigationRegistration(owner: ObjectIdentifier(node), revision: node.bodyRevision, make: { element in
                destination(element.value as! Data)
            })
        }
        return child
    }
}

@MainActor private protocol NavigationToolbarItem {
    var itemView: any View { get }
}
extension ToolbarItem: NavigationToolbarItem {
    var itemView: any View { content }
}

private func isEmptyToolbarContent<V: View>(_ view: V) -> Bool {
    V.self == EmptyView.self || V.Body.self == EmptyView.self
}

internal nonisolated struct NavigationToolbarView<Content: View, Items: ToolbarContent>: View, LayoutView {
    let content: Content
    let toolbar: Items
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let contentNode = node.child(0)
        node.retiresToolbarLast = engine.navigationScreen != nil
        let item = toolbar as? any NavigationToolbarItem
        if let screen = engine.navigationScreen, !screen.legacy, let previous = node.updateValue as? any View, let item, !equal(previous, item.itemView) {
            contentNode.refreshNavigationContent()
        }
        node.updateValue = item?.itemView
        let removalStart = engine.removalPosition
        let child = engine.build(content, node: contentNode, environment: environment, revision: revision)
        guard let item, engine.navigationScreen?.defersRootBar != true,
              !isEmptyToolbarContent(item.itemView) else { return child }
        let contentRemovals = engine.navigationScreen?.isVisible == false ? engine.takeRemovals(from: removalStart) : []
        let itemNode = node.child(1)
        var itemEnvironment = environment.withoutBadges
        if engine.navigationScreen != nil && environment.colorScheme == .dark { itemEnvironment[DarkBarItemKey.self] = true }
        if engine.navigationScreen != nil { itemEnvironment[BarItemKey.self] = true }
        let itemLayout = engine.build(item.itemView, node: itemNode, environment: itemEnvironment, revision: revision)
        engine.appendRemovals(contentRemovals)
        if let screen = engine.navigationScreen {
            let input = NavigationToolbarInput(view: item.itemView, node: itemNode, environment: itemEnvironment, revision: revision)
            screen.toolbar.append(NavigationToolbarLayout(layout: itemLayout, input: input))
            return child
        }
        // An unattached toolbar still measures its content and contributes preferences (U7).
        var result = child
        result.draw = { rect, _ in
            var preferences = child.render(in: rect)
            let size = itemLayout.size(.zero)
            let frame = placed(size, in: .zero, alignment: .center, environment: environment)
            merge(&preferences, HiddenLayout.$active.withValue(true) { itemLayout.render(in: frame) })
            return preferences
        }
        result.finish = { $0 }
        return result
    }
}

internal nonisolated struct NavigationLinkView<Label: View>: View, LayoutView {
    let label: Label
    let target: NavigationTarget?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let mount = engine.navigationMount
        engine.navigationScreen?.hasLink = true
        var labelEnvironment = environment
        labelEnvironment.isEnabled = environment.isEnabled && mount != nil && target != nil
        labelEnvironment.takeLinkStyle(inList: engine.isBuildingList)
        let action = TapAction.button { if let target { mount?.activate(target) } }
        let child = TapLayoutView(content: label, count: 1, action: action, isButton: true)
            .layout(engine: engine, node: node, environment: labelEnvironment, revision: revision)
        guard engine.isBuildingList else { return child }
        let disclosureWidth: CGFloat = 22
        var result = child
        // A linked row fills the width it is offered, so that its mark stands at the row's edge.
        result.sizing = { offer in
            let unspecified = offer.width.isNaN || offer.width == .greatestFiniteMagnitude
            let size = child.size(CGSize(width: offer.width.isNaN ? .nan : max(0, offer.width - disclosureWidth), height: offer.height))
            let width = size.width + disclosureWidth
            return CGSize(width: unspecified ? width : max(width, offer.width), height: size.height)
        }
        result.draw = { rect, _ in
            let width = max(0, rect.width - disclosureWidth)
            let x = environment.layoutDirection == .rightToLeft ? rect.maxX - width : rect.minX
            let frame = CGRect(x: x, y: rect.minY, width: width, height: rect.height)
            if labelEnvironment.isEnabled && !HiddenLayout.active {
                engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: rect, count: 1, action: action))
            }
            let size = child.size(frame.size)
            let preferences = child.render(in: placed(size, in: frame, alignment: .leading, environment: environment))
            engine.drawDisclosureMark(in: rect, enabled: labelEnvironment.isEnabled, environment: environment)
            return preferences
        }
        result.finish = { $0 }
        return result
    }
}

internal nonisolated struct NavigationStackView<Root: View>: View, LayoutView {
    let root: Root
    let path: Binding<NavigationPath>?
    let elementType: ObjectIdentifier?
    var legacy = false
    var automaticStyle = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let mount = (node.updateValue as? NavigationMount) ?? NavigationMount()
        node.updateValue = mount
        mount.node = node
        if mount.initialRevision == nil { mount.initialRevision = revision }
        mount.binding = path
        mount.elementType = elementType
        let navigation = mount.controller
        node.removal = {
            navigation.willMove(toParent: nil)
            navigation.viewIfLoaded?.removeFromSuperview()
            navigation.removeFromParent()
            mount.automaticContainer?.removeFromSuperview()
        }
        if let path {
            let newPath = EvaluationContext.mountedBindingRead.withValue(true) {
                EvaluationContext.evaluate(on: node) { path.wrappedValue }
            }
            if newPath != mount.path {
                mount.path = newPath
                mount.pushed.removeAll()
            }
        }
        let previousMount = engine.navigationMount
        let previousScreen = engine.navigationScreen
        engine.navigationMount = mount
        defer {
            engine.navigationMount = previousMount
            engine.navigationScreen = previousScreen
        }
        var screens: [NavigationScreen] = []
        var screenKeys: [AnyHashable] = []
        var screenLayouts: [ViewLayout] = []
        var screenViews: [any View] = []
        var resolvingScreen: ViewNode?
        func build(_ view: any View, key: AnyHashable) -> ViewLayout {
            let screen = NavigationScreen()
            screen.legacy = legacy
            screen.isPushed = !screens.isEmpty
            screen.defersRootBar = automaticStyle && screens.isEmpty && mount.initialRevision == revision
            screen.search = environment[SearchConfigurationKey.self]
            screens.append(screen)
            screenKeys.append(key)
            // No screen of a stack that is itself off the screen is visible.
            screen.isVisible = previousScreen?.isVisible != false && (screens.count == 1 + mount.path.count + mount.pushed.count || (!mount.didInstall && screens.count == 1))
            engine.navigationScreen = screen
            let childNode = node.child(key)
            var screenEnvironment = environment
            // A presentation reads the write again in the root screen only.
            if mount.holdsAccessibilityWrites(of: key, environment: environment, engine: engine) {
                screenEnvironment.holdsAccessibilityWrites = true
            } else if screen.isPushed {
                screenEnvironment.holdsAccessibilityWrites = false
            }
            let layout = engine.build(view, node: childNode, environment: screenEnvironment, revision: node.screenRevision(key, else: revision))
            let bodyRevision = childNode.navigationBodyRevision
            if let previous = mount.screenRevisions[key], previous != bodyRevision { mount.preferences.removeValue(forKey: key) }
            mount.screenRevisions[key] = bodyRevision
            screenLayouts.append(layout)
            screenViews.append(view)
            return layout
        }
        let pathChanged = mount.lastRenderedPath != mount.path
        mount.lastRenderedPath = mount.path
        var visible = build(root, key: 0)
        mount.registrations = screens[0].registrations
        var currentDestinations: [NavigationScreenIdentity: (element: NavigationElement, owner: ObjectIdentifier?, revision: Int, view: any View)] = [:]
        for (index, element) in mount.path.elements.enumerated() {
            let key = NavigationScreenIdentity(position: index, type: element.type)
            let registration = mount.registrations[element.type]
            if engine.isRendering, registration != nil, let previous = mount.destinations[key],
               previous.owner == nil, previous.element == element {
                // Resolve a waiting element by removing its placeholder before pushing
                // the registered destination. The preceding screen appears in between (T5).
                let index = screens.count - 1
                let preceding = screens[index]
                preceding.isVisible = true
                preceding.title = nil
                preceding.search = environment[SearchConfigurationKey.self]
                preceding.refreshesList = false
                preceding.toolbar.removeAll()
                preceding.registrations.removeAll()
                preceding.hasLink = false
                engine.navigationScreen = preceding
                let precedingNode = node.child(screenKeys[index])
                visible = engine.build(screenViews[index], node: precedingNode, environment: environment, revision: revision)
                screenLayouts[index] = visible
                resolvingScreen = precedingNode
                break
            }
            let destination: (element: NavigationElement, owner: ObjectIdentifier?, revision: Int, view: any View)
            if let previous = mount.destinations[key], let registration, previous.element == element,
               previous.owner == registration.owner, previous.revision == registration.revision || pathChanged,
               !node.destinationChanged(key) {
                destination = (element, registration.owner, registration.revision, previous.view)
            } else if let registration {
                destination = (element, registration.owner, registration.revision, node.makeDestination(key, engine: engine) { registration.make(element) })
            } else {
                destination = (element, nil, -1, EmptyView())
            }
            currentDestinations[key] = destination
            visible = build(destination.view, key: key)
            mount.registrations.merge(screens.last!.registrations) { first, _ in first }
            // A path may retain values beyond an unresolved screen. These do not
            // get controllers until the missing registration becomes available (T2).
            if registration == nil { break }
        }
        mount.forgetScreens(except: screenKeys)
        mount.destinations = currentDestinations
        mount.presentedPathCount = currentDestinations.count
        if resolvingScreen == nil {
            for (index, destination) in mount.pushed.enumerated() {
                visible = build(destination, key: "destination-\(index)")
                mount.registrations.merge(screens.last!.registrations) { first, _ in first }
            }
        }
        let screen = screens.last!
        let hasBack = screens.count > 1
        let hasTitle = !(screen.title ?? "").isEmpty
        let compactHeight = engine.host?.traitCollection.verticalSizeClass == .compact
        let largeTitle = !compactHeight && (screen.defersRootBar || (hasTitle && !(screens[0].title ?? "").isEmpty))
        // A presented search hides the bar and lifts the field above the keyboard.
        let presentsSearch = screen.search?.session.active == true
        let barHeight: CGFloat = presentsSearch ? 0 : largeTitle ? 106 : (hasTitle || hasBack || !screen.toolbar.isEmpty || screen.search != nil ? 54 : 0)
        let refreshRoot = !mount.didInstall && path != nil && (!screens[0].registrations.isEmpty || screens[0].hasLink || !mount.path.isEmpty)
        let layout = visible
        return ViewLayout(count: 1, sizing: { offer in
            CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
        }, draw: { rect, _ in
            let safe = engine.detachedSheetInsets ?? engine.tabInsets ?? engine.host?.safeAreaInsets ?? .zero
            let hostFrame = engine.host.map { $0.convert($0.bounds, to: $0.window) } ?? rect
            let safeTop = hostFrame.minY + safe.top
            let safeBottom = hostFrame.maxY - safe.bottom
            let keyboard = engine.keyboardOverlap(hostFrame)
            let frameTop = rect.minY <= safeTop ? min(rect.minY, hostFrame.minY) : rect.minY
            // Content that ends at the keyboard or below the container's safe area reaches the screen's edge.
            let frameBottom = rect.maxY >= min(safeBottom, hostFrame.maxY - keyboard) ? max(rect.maxY, hostFrame.maxY) : rect.maxY
            let contentTop = max(rect.minY, safeTop)
            let contentBottom = max(contentTop, min(rect.maxY, safeBottom))
            let top = contentTop - frameTop
            let bottom = frameBottom - contentBottom
            let span = horizontalSpan(rect, host: hostFrame, safe: safe)
            let frame = CGRect(x: span.frame.lowerBound, y: frameTop,
                               width: span.frame.upperBound - span.frame.lowerBound, height: frameBottom - frameTop)
            let contentHeight = contentBottom - contentTop
            let minimumTop: CGFloat = compactHeight ? 24 : engine.inheritedEnvironment == nil ? 10 : 16
            let clearance = barHeight > 0 ? min(contentHeight, max(0, minimumTop - top)) : 0
            let barFrame = CGRect(x: frame.minX, y: contentTop + clearance, width: frame.width, height: min(contentHeight - clearance, barHeight))
            var searchInset = screen.search == nil ? 0 : NavigationSearchView.additionalInset
            if presentsSearch, let window = engine.host?.window {
                let fieldTop = window.bounds.maxY - nashiKeyboardFrame().height - NavigationSearchView.presentedSpan
                searchInset = max(searchInset, contentBottom - (fieldTop - NavigationSearchView.topMargin))
            }
            let region = CGRect(x: span.content.lowerBound, y: barFrame.maxY, width: span.content.upperBound - span.content.lowerBound,
                                height: max(0, contentBottom - barFrame.maxY - searchInset))
            let oldDrawingView = engine.drawingView
            let oldRegion = engine.navigationRegion
            let oldMount = engine.navigationMount
            let oldScreen = engine.navigationScreen
            engine.navigationMount = mount
            defer { engine.navigationMount = oldMount; engine.navigationScreen = oldScreen }
            let scrollingTitle = largeTitle && !presentsSearch && layout.isScrollingList ? screen.title : nil
            let priorRegion = mount.screenGeometry[screenKeys.last!]?.safeRegion
            let replacesNonScrollingTitle = scrollingTitle != nil && priorRegion?.hasLargeTitle == true && priorRegion?.title == nil
            let visibleRegion = NavigationRegion(frame: frame, insets: UIEdgeInsets(top: top + clearance + barFrame.height, left: span.content.lowerBound - frame.minX, bottom: bottom + searchInset, right: frame.maxX - span.content.upperBound), hasLargeTitle: largeTitle && !presentsSearch, title: scrollingTitle, replacesNonScrollingTitle: replacesNonScrollingTitle, isPushed: hasBack)
            engine.navigationRegion = visibleRegion
            if let host = engine.host, let owner = engine.controller, !HiddenLayout.active {
                let staysOnScreen = mount.visibleScreen == screenKeys.last
                if !staysOnScreen {
                    mount.visibleScreen = screenKeys.last
                    mount.presentation += 1
                }
                let itemCount = screen.toolbar.count { $0.layout.count > 0 }
                let firstButtonArrives = itemCount == 1 && mount.fieldAwaitingItem == mount.presentation
                    && !mount.screensWithItem.contains(screenKeys.last!)
                if itemCount > 0 { mount.screensWithItem.insert(screenKeys.last!) }
                mount.screensWithItem.formIntersection(screenKeys)
                let navigation = mount.controller
                let attaching = navigation.parent !== owner
                if attaching { owner.addChild(navigation) }
                // Automatic NavigationView has an enclosing public UIView in its
                // mounted hierarchy (titled_default and title_change_default).
                if automaticStyle {
                    let container = mount.automaticContainer ?? UIView(frame: .zero)
                    mount.automaticContainer = container
                    if container.superview !== host { host.addSubview(container) }
                    container.frame = host.convert(frame, from: host.window)
                    container.backgroundColor = host.backgroundColor
                    if navigation.view.superview !== container { container.addSubview(navigation.view) }
                } else {
                    mount.automaticContainer?.removeFromSuperview()
                    if navigation.view.superview !== host { host.addSubview(navigation.view) }
                }
                if attaching { navigation.didMove(toParent: owner) }
                let controllers = zip(screenKeys, screens).map { key, screen -> UIViewController in
                    let controller = mount.controllers[key] ?? NavigationHostingController(nibName: nil, bundle: nil)
                    mount.controllers[key] = controller
                    if controller.navigationItem.title != screen.title { controller.navigationItem.title = screen.title }
                    controller.navigationItem.largeTitleDisplayMode = largeTitle && (screen.defersRootBar || screen.title?.isEmpty == false) ? .always : .never
                    return controller
                }
                mount.controllers = mount.controllers.filter { screenKeys.contains($0.key) }
                if navigation.viewControllers != controllers { navigation.setViewControllers(controllers, animated: false) }
                navigation.view.frame = navigation.view.superview?.convert(frame, from: host.window) ?? frame
                navigation.view.isUserInteractionEnabled = false
                navigation.view.tintColor = environment.tintColor
                let bar = navigation.navigationBar
                if bar.prefersLargeTitles != largeTitle { bar.prefersLargeTitles = largeTitle }
                mount.bar.presentsScrollingTitle = largeTitle && layout.isScrollingList
                if !screen.refreshesList { mount.bar.installRefreshControl(nil) }
                let coveredDestination = screens.count > 2 && screens.dropLast().last?.title?.isEmpty == false
                mount.bar.retainsEmptyTitle = hasBack && (mount.bar.retainsEmptyTitle || (!hasTitle && coveredDestination && layout.count > 0))
                bar.setNeedsLayout()
                if barHeight > 0 {
                    if bar.superview == nil { navigation.view.addSubview(bar) }
                    bar.frame = navigation.view.convert(barFrame, from: host.window)
                } else { bar.removeFromSuperview() }
                engine.drawingView = navigation.topViewController?.view
                let coveredSearches = screens.dropLast().compactMap { $0.search?.session }
                    .filter { $0 !== screen.search?.session }
                mount.searchView.suspend(covered: coveredSearches)
                if let search = screen.search, !screen.defersSearchRowPresentation {
                    let searchFrame = CGRect(x: frame.minX, y: region.maxY, width: frame.width,
                                             height: max(0, frame.maxY - region.maxY))
                    let searchView = mount.searchView
                    if searchView.superview !== navigation.view { navigation.view.addSubview(searchView) }
                    searchView.frame = navigation.view.convert(searchFrame, from: host.window)
                    // A presented field turns compact when a list replaces the content above it,
                    // its first button appears, or its screen changes beside a button, on a large-title root.
                    let changesBesideItem = engine.passFollowsChange && itemCount > 0
                        && mount.fieldBesideItem == mount.presentation
                    let turnsCompact = mount.presentsRootScreen && largeTitle
                        && ((replacesNonScrollingTitle && staysOnScreen) || firstButtonArrives || changesBesideItem)
                    searchView.configure(search, turnsCompact: turnsCompact)
                    if search.session.isSuspended { engine.enqueueDelivery { searchView.resume() } }
                    mount.fieldAwaitingItem = itemCount == 0 ? mount.presentation : nil
                    mount.fieldBesideItem = itemCount > 0 ? mount.presentation : nil
                    engine.searchInputRegions.append(searchView)
                } else {
                    mount.searchView.removeFromSuperview()
                    mount.fieldAwaitingItem = nil
                    mount.fieldBesideItem = nil
                }
            }
            for index in screenKeys.dropLast().indices where mount.preferences[screenKeys[index]] == nil {
                engine.navigationScreen = screens[index]
                let covered = screenLayouts[index]
                let key = screenKeys[index]
                let coveredFrame: CGRect
                if let previous = mount.screenGeometry[key], covered.size(previous.offer) == previous.contentFrame.size {
                    // Covered content with unchanged dimensions keeps its last presented region (N11).
                    coveredFrame = previous.contentFrame
                    engine.navigationRegion = previous.safeRegion
                } else {
                    mount.screenGeometry.removeValue(forKey: key)
                    coveredFrame = placed(covered.size(.zero), in: .zero, alignment: .center, environment: environment)
                    engine.navigationRegion = visibleRegion
                }
                let render = { HiddenLayout.$active.withValue(true) { covered.render(in: coveredFrame) } }
                mount.preferences[key] = index == 0 || mount.presentedScreens.contains(key) ? render() : engine.measureUnpresentedScreen(render)
            }
            engine.navigationScreen = screen
            engine.navigationRegion = visibleRegion
            let contentFrame = placed(layout.size(region.size), in: region, alignment: .center, environment: environment)
            let visibleKey = screenKeys.last!
            mount.screenGeometry[visibleKey] = NavigationScreenGeometry(offer: region.size, contentFrame: contentFrame, safeRegion: visibleRegion)
            // A list that scrolled under the bar reports itself while it renders.
            mount.scrolledContent = nil
            mount.preferences[visibleKey] = layout.render(in: contentFrame)
            if !HiddenLayout.active { mount.bar.showScrolledContent(mount.scrolledContent) }
            mount.screenGeometry = mount.screenGeometry.filter { screenKeys.contains($0.key) }
            mount.preferences = mount.preferences.filter { screenKeys.contains($0.key) }
            mount.screenRevisions = mount.screenRevisions.filter { screenKeys.contains($0.key) }
            mount.presentedScreens.insert(screenKeys.last!)
            mount.presentedScreens.formIntersection(screenKeys)
            engine.drawingView = oldDrawingView
            engine.navigationRegion = oldRegion
            var preferences: Preferences = [:]
            var visibleToolbarIDs: Set<ObjectIdentifier> = []
            // The span of the shown items' capsules, shaped as one.
            var itemSpan = CGRect.null
            for (index, key) in screenKeys.enumerated() {
                if let value = mount.preferences[key] { merge(&preferences, value) }
                let shown = index == screenKeys.count - 1 && barHeight > 0
                var trailing = rect.maxX - 16
                for item in screens[index].toolbar {
                    let layout = item.layout
                    let alone = screens[index].toolbar.count == 1
                    let (size, capsuleWidth) = item.input.measure(layout, width: rect.width, alone: alone)
                    let y = (shown ? barFrame.minY : 0) + (44 - size.height) / 2
                    let frame = CGRect(x: trailing - (capsuleWidth + size.width) / 2, y: y, width: size.width, height: size.height)
                    engine.navigationScreen = screens[index]
                    if shown, !HiddenLayout.active, let host = engine.host {
                        let identity = ObjectIdentifier(item.node)
                        visibleToolbarIDs.insert(identity)
                        let itemView = mount.toolbarViews[identity] ?? NavigationToolbarHostingView(frame: .zero)
                        mount.toolbarViews[identity] = itemView
                        itemView.isUserInteractionEnabled = false
                        if itemView.superview !== mount.bar { mount.bar.addSubview(itemView) }
                        itemView.frame = mount.bar.convert(frame, from: host.window)
                        engine.drawingView = itemView
                        merge(&preferences, layout.render(in: frame))
                        engine.drawingView = oldDrawingView
                        if layout.count > 0 && !layout.isHidden {
                            let capsule = CGRect(x: trailing - capsuleWidth, y: barFrame.minY, width: capsuleWidth, height: 44)
                            itemSpan = itemSpan.union(mount.bar.convert(capsule, from: host.window))
                        }
                    } else {
                        let render = { HiddenLayout.$active.withValue(true) { layout.render(in: frame) } }
                        let value = index == 0 || mount.presentedScreens.contains(key) ? render() : engine.measureUnpresentedScreen(render)
                        merge(&preferences, value)
                    }
                    trailing -= capsuleWidth + 8
                }
            }
            for (key, items) in mount.previousToolbars where !screenKeys.contains(key) {
                let departing = NavigationScreen()
                departing.isVisible = false
                engine.navigationScreen = departing
                engine.measureDepartingToolbar {
                    var trailing = rect.maxX - 16
                    for item in items {
                        let layout = engine.build(item.view, node: item.node, environment: item.environment, revision: item.revision)
                        let (size, capsuleWidth) = item.measure(layout, width: rect.width, alone: items.count == 1)
                        let frame = CGRect(x: trailing - (capsuleWidth + size.width) / 2, y: (44 - size.height) / 2, width: size.width, height: size.height)
                        _ = HiddenLayout.$active.withValue(true) { layout.render(in: frame) }
                        trailing -= capsuleWidth + 8
                    }
                }
            }
            mount.previousToolbars = Dictionary(uniqueKeysWithValues: zip(screenKeys, screens.map { $0.toolbar.map(\.input) }))
            for (key, view) in mount.toolbarViews where !visibleToolbarIDs.contains(key) { view.removeFromSuperview() }
            mount.toolbarViews = mount.toolbarViews.filter { visibleToolbarIDs.contains($0.key) }
            mount.showsItemShape(itemSpan.isNull ? nil : itemSpan, dark: environment.colorScheme == .dark)
            if barHeight > 0 && hasBack && !HiddenLayout.active {
                let back = CGRect(x: barFrame.minX + 16, y: barFrame.minY, width: 44, height: 44)
                engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: back, count: 1, action: .button { mount.back() }))
            }
            if let resolvingScreen {
                let resolvingPath = mount.path
                engine.enqueueDelivery {
                    if (mount.binding?.wrappedValue ?? mount.path) == resolvingPath {
                        let removals = resolvingScreen.transferNavigationAppearance()
                        for removal in removals { removal() }
                    }
                    engine.invalidate()
                }
            }
            if !mount.didInstall {
                mount.didInstall = true
                // The initial root toolbar moves from its initial appearance into
                // its navigation-bar host. Later destinations mount directly there.
                if !legacy && !hasBack && !screen.toolbar.isEmpty {
                    let items = screen.toolbar.map(\.input)
                    engine.enqueueDelivery {
                        let removals = items.reversed().flatMap { $0.node.transferNavigationAppearance() }
                        for item in items where item.reevaluatesLabel {
                            // Reevaluate the button label when it moves into the bar host.
                            item.node.children[0]?.refreshNavigationContent()
                        }
                        for removal in removals { removal() }
                        engine.invalidate()
                    }
                }
                if refreshRoot, let root = node.children[0] {
                    root.refreshInstalledContent()
                    engine.invalidate()
                }
            }
            return preferences
        })
    }
}

// The navigation containers own their mounted layout directly, including erased path values.
extension NavigationStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        engine.accessibility.container(NavigationStackView(root: root, path: path, elementType: elementType)
            .layout(engine: engine, node: node, environment: environment, revision: revision), engine: engine)
    }
}
extension NavigationLink: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        NavigationLinkView(label: label, target: target).layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}

private enum NavigationStackStyleKey: EnvironmentKey {
    static let defaultValue = false
}

internal nonisolated struct NavigationViewStyleView<Content: View, Style: NavigationViewStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard style is StackNavigationViewStyle || style is DefaultNavigationViewStyle else {
            nashiUnimplemented("View.navigationViewStyle(_:)")
        }
        var environment = environment
        environment[NavigationStackStyleKey.self] = style is StackNavigationViewStyle
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

@MainActor private protocol NavigationColumns {
    var firstColumn: (any View)? { get }
}

extension TupleView: NavigationColumns {
    @MainActor var firstColumn: (any View)? { children().first?.view }
}

extension NavigationView: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let root = (content as? any NavigationColumns)?.firstColumn ?? content
        return engine.accessibility.container(NavigationStackView(
            root: AnyView(root), path: nil, elementType: nil, legacy: true,
            automaticStyle: !environment[NavigationStackStyleKey.self])
            .layout(engine: engine, node: node, environment: environment, revision: revision), engine: engine)
    }
}
