// SPDX-License-Identifier: Apache-2.0

@_spi(Reflection) import Swift
import Foundation
import Glibc
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

// Internal Swift ABI entry point defined in QuartzCore/CALayer.swift.
@_silgen_name("_NashiAddLayerBlur")
private func nashiAddLayerBlur(_ layer: CALayer, _ radius: CGFloat, _ opaque: Bool, _ extent: CGRect?)
@_silgen_name("_NashiRemoveLayerBlurs")
private func nashiRemoveLayerBlurs(_ layer: CALayer)

@_silgen_name("_NashiSetLayerClipPath")
internal func nashiSetLayerClipPath(_ layer: CALayer, _ path: CGPath)

// The safe area of hosted content: the container's, and the keyboard's while it is up.
internal struct SafeArea {
    let frame: CGRect
    let container: UIEdgeInsets
    let keyboard: CGFloat
    // How much of the insets modifiers have added to the screen's.
    var added = UIEdgeInsets.zero

    // Content that ends at or above the keyboard is inset by it; content that reaches
    // past its top has ignored it.
    func insets(endingAt maxY: CGFloat) -> UIEdgeInsets {
        var insets = container
        if keyboard > container.bottom && maxY <= frame.maxY - keyboard { insets.bottom = keyboard }
        return insets
    }
}

@MainActor internal final class ViewEngine {
    weak var host: HostingView?
    weak var controller: UIViewController?
    var systemParts = SystemPartsPreference()
    var navigationMount: NavigationMount?
    var navigationScreen: NavigationScreen?
    var navigationRegion: NavigationRegion?
    // The safe area a tab view leaves its content, in place of the device's.
    var tabInsets: UIEdgeInsets?
    /// The top of the tab bar over the content being drawn, in window coordinates.
    var tabBarTop: CGFloat?
    var toolbarScope: ToolbarScope?
    // The safe area inside a modifier that adds to it, while its content is drawn.
    var addedArea: SafeArea?
    lazy var root = ViewNode(engine: self)
    private var revision = 0
    var colorLayers: [CALayer] = []
    let animation = AnimationDriver()
    /// Counts what a draw puts on screen as UIKit views, which a scale cannot reach.
    var placedViews: Int { formViews.count + indicatorViews.count + listContainers.count + keptViews.count }
    /// The views this pass put or found in the hosting view, where they stay between passes.
    var keptViews: [UIView] = []
    private var blurredLayers: [CALayer] = []
    private var indicatorViews: [IndicatorContainer] = []
    var listContainers: [UIView] = []
    var scrollScope: ScrollScope?
    // Set while what a scroll view or a list scrolls is drawn.
    var drawsScrolledContent = false
    let accessibility = AccessibilityElements()
    let textEntry = TextEntry()
    /// Tells the list drawn under `point` of the window of a touch; its rows are drawn outside its scroll view.
    func touchList(at point: CGPoint) {
        for container in listContainers {
            for case let list as ListScrollContainer in container.subviews { list.touched(at: point) }
        }
    }
    var isBuildingList = false
    /// The rounded card of the list row being drawn, in the window.
    var rowCard: CGRect?
    var isDiscoveringListRows = false
    var isMeasuringListRow = false
    var recordRowTextFrame: ((CGRect) -> Void)?
    var drawingView: UIView?
    var exposesNavigationMenuImage = false
    private var navigationMenuImages: [UIImageView] = []
    struct HitMask {
        let rect: CGRect
        let path: Path
        let evenOdd: Bool
        var toLocal = CGAffineTransform.identity
        func contains(_ window: CGPoint) -> Bool {
            let point = window.applying(toLocal)
            return rect.contains(point) && path.containsForHitTesting(
                CGPoint(x: point.x - rect.minX, y: point.y - rect.minY),
                evenOdd: evenOdd)
        }
    }
    var formViews: [UIView] = []
    // What the effects around the view being drawn do to a point of the window.
    var effectTransform = CGAffineTransform.identity
    var dragRegions: [FormDragRegion] = []
    struct TapRegion {
        let node: ObjectIdentifier
        let rect: CGRect
        let count: Int
        let action: TapAction
        var masks: [HitMask] = []
        var toLocal = CGAffineTransform.identity
        var press: ((Bool) -> Void)? = nil
        func contains(_ point: CGPoint) -> Bool {
            rect.contains(point.applying(toLocal)) && masks.allSatisfy { $0.contains(point) }
        }
    }
    var tapRegions: [TapRegion] = []
    /// What the last pass drew under opacities on their way, and whether a frame needs a pass all the same.
    var fadingParts: [FadingPart] = []
    var solidColorParts: [SolidColorPart] = []
    var framesNeedPasses = false
    var isDrawingPass: Bool { rendering }
    var searchInputRegions: [NavigationSearchRegion] = []
    /// The bars of this picture, which take the touches over what lies under them.
    var coveringBars: [UIView] = []
    var rootRevision = 0
    var refreshRoot: (() -> Void)?
    func nextRevision() -> Int { revision += 1; return revision }
    private var layoutScheduled = false
    private var rendering = false
    private var hasRendered = false
    private(set) var renderCount = 0
    private var renderRequested = false
    private var requestedFrame: CGRect?
    private var layoutRounds = LayoutRounds()
    // Whether state or the environment changed since the last pass, and before the pass under way.
    var changePending = false
    var timelinePassPending = false
    private(set) var passFollowsChange = false
    private var preferenceActions: [() -> Void] = []
    private var updateActions: [() -> Void] = []
    private var listUpdateActions: [() -> Void] = []
    private var removalActions: [() -> Void] = []
    var departures: [@MainActor () -> Void] = []
    var drawEffects: [DrawEffect] = []
    private var deliveryActions: [() -> Void] = []
    private var isMeasuringNavigationTransition = false
    var isRendering: Bool { rendering && !isMeasuringListRow && !isMeasuringNavigationTransition }
    var updatePosition: Int { updateActions.count }
    func takeUpdates(from position: Int) -> [() -> Void] {
        let actions = Array(updateActions[position...])
        updateActions.removeSubrange(position...)
        return actions
    }
    func appendUpdates(_ actions: [() -> Void]) { updateActions.append(contentsOf: actions) }
    var removalPosition: Int { removalActions.count }
    func takeRemovals(from position: Int) -> [() -> Void] {
        let actions = Array(removalActions[position...])
        removalActions.removeSubrange(position...)
        return actions
    }
    func appendRemovals(_ actions: [() -> Void]) { removalActions.append(contentsOf: actions) }
    func appendListUpdates(_ actions: [() -> Void]) { listUpdateActions.append(contentsOf: actions) }
    func enqueueUpdate(_ action: @escaping () -> Void) { updateActions.append(action) }
    func enqueueRemoval(_ action: @escaping () -> Void) { removalActions.append(action) }
    func enqueueDelivery(_ action: @escaping () -> Void) { deliveryActions.append(action) }

    func measureDepartingToolbar(_ measure: () -> Void) {
        let previous = isMeasuringNavigationTransition
        isMeasuringNavigationTransition = true
        defer { isMeasuringNavigationTransition = previous }
        measure()
    }

    func measureUnpresentedScreen(_ render: () -> Preferences) -> Preferences {
        let position = preferenceActions.count
        let preferences = render()
        preferenceActions.removeSubrange(position...)
        return preferences
    }

    func enqueuePreference(_ action: @escaping () -> Void) { preferenceActions.append(action) }

    /// For a change of state, input or environment.
    func invalidate() {
        layoutRounds.noteChange()
        schedulePass()
    }

    /// Notes an input consumed by the layout pass already in progress.
    func noteInputInPass() { layoutRounds.noteChange() }

    /// For a layout that needs another pass because of what it measured itself.
    func requestLayout(of view: String, because reason: String) {
        layoutRounds.noteLayout(of: view, because: reason)
        schedulePass()
    }

    private func schedulePass() {
        if rendering { renderRequested = true }
        host?.setNeedsLayout()
        guard !layoutScheduled else { return }
        layoutScheduled = true
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.layoutScheduled = false
                if let window = self.host?.window { window.layoutIfNeeded() }
                else { self.renderOutsideWindow() }
            }
        }
    }
    func sizeThatFits(_ view: any View, proposal: CGSize) -> CGSize {
        let cost = NashiCostParts.begin(.layout)
        defer { NashiCostParts.end(cost) }
        defer { finish(root, measuring: true) }
        let layout = EvaluationContext.atRoot { build(view, node: root, environment: rootEnvironment(), revision: rootRevision) }
        let insets = host?.safeAreaInsets ?? .zero
        let horizontal = insets.left + insets.right
        let vertical = insets.top + insets.bottom
        func contentProposal(_ dimension: CGFloat, inset: CGFloat) -> CGFloat {
            if !dimension.isFinite || dimension == .greatestFiniteMagnitude { return dimension }
            return max(0, dimension - inset)
        }
        if layout.sizing != nil {
            let size = layout.size(CGSize(width: proposal.width.isFinite ? contentProposal(proposal.width, inset: horizontal) : CGFloat.nan, height: proposal.height.isFinite ? contentProposal(proposal.height, inset: vertical) : CGFloat.nan))
            let scale = layout.fitsInWholePoints ? 1 : UIScreen.main.scale
            return CGSize(width: ((size.width + horizontal) * scale).rounded(.up) / scale,
                          height: ((size.height + vertical) * scale).rounded(.up) / scale)
        }
        let count = max(1, layout.measurementCount)
        let spacing = layout.minimumHeight
        func fitted(_ dimension: CGFloat, ideal: CGFloat, minimum: CGFloat = 0) -> CGFloat {
            if dimension.isNaN || dimension == .infinity || dimension == .greatestFiniteMagnitude { return ideal }
            return max(minimum, dimension)
        }
        let height = fitted(contentProposal(proposal.height, inset: vertical), ideal: layout.idealHeight, minimum: spacing)
        // Distribute the remaining space among the remaining children in order.
        var remaining = height - spacing
        var total: CGFloat = 0
        for index in 0..<count {
            let childHeight = remaining / CGFloat(count - index)
            remaining -= childHeight
            total += childHeight
            if index + 1 < count { total += spacing / CGFloat(count - 1) }
        }
        let pixel = 1 / UIScreen.main.scale
        func aligned(_ dimension: CGFloat) -> CGFloat {
            dimension <= .greatestFiniteMagnitude * pixel ? (dimension / pixel).rounded(.up) * pixel : dimension
        }
        return CGSize(width: aligned(fitted(contentProposal(proposal.width, inset: horizontal), ideal: 10) + horizontal), height: aligned(total + vertical))
    }

    // The height of `frame`, in window coordinates, that the keyboard covers.
    func keyboardOverlap(_ frame: CGRect) -> CGFloat {
        guard nashiKeyboardIsUp(), let window = host?.window else { return 0 }
        let top = nashiKeyboardFrame().minY - window.frame.minY
        return max(0, min(frame.height, frame.maxY - top))
    }

    func safeArea(of host: UIView) -> SafeArea {
        if let addedArea { return addedArea }
        let device = detachedSheetInsets ?? tabInsets ?? host.safeAreaInsets
        let frame = navigationRegion?.frame ?? host.convert(host.bounds, to: host.window)
        var container = navigationRegion?.insets ?? device
        var keyboard = keyboardOverlap(frame)
        // A navigation region already ends above the keyboard, unless it ignores it.
        if let region = navigationRegion, keyboard > device.bottom {
            if region.insets.bottom >= keyboard {
                keyboard = region.insets.bottom
                container.bottom = device.bottom
            } else {
                keyboard = 0
            }
        }
        return SafeArea(frame: frame, container: container, keyboard: keyboard)
    }

    // GeometryProxy memo: a measured container inherits the margins of the
    // safe region along the edges it meets. Content inside the region has none.
    func geometryInsets(for rect: CGRect, environment: EnvironmentValues) -> EdgeInsets {
        guard let host else { return EdgeInsets() }
        let insets = safeArea(of: host).edgeInsets(of: rect)
        let rightToLeft = environment.layoutDirection == .rightToLeft
        return EdgeInsets(top: insets.top, leading: rightToLeft ? insets.right : insets.left,
                          bottom: insets.bottom, trailing: rightToLeft ? insets.left : insets.right)
    }

    var inheritedEnvironment: EnvironmentValues?
    // Set by `UIHostingController.sizeThatFits(in:)`: content asked for its size appears also while
    // its controller was never in a window (docs/spec/SwiftUI/ViewTask.md, "Oracle answers").
    var loadSizedHost: (() -> HostingView?)?
    var hasBeenInWindow = false
    private(set) var appearedOutsideWindow = false
    private var outsideScheduled = false
    // On the next pass of the run loop, not inside the call that asks.
    func renderOutsideWindow() {
        guard loadSizedHost != nil, !hasBeenInWindow, !outsideScheduled else { return }
        outsideScheduled = true
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.outsideScheduled = false
                guard !self.hasBeenInWindow, let host = self.loadSizedHost?(), host.window == nil else { return }
                self.appearedOutsideWindow = true
                self.render(host.root, in: host.bounds)
            }
        }
    }
    let environmentActions = EnvironmentActionState()
    var detachedSheetInsets: UIEdgeInsets?
    var presentation: PresentationState?
    // Set until the turn after the host's content is installed.
    private var holdsAccessibilityWrites = true
    private var releaseScheduled = false
    func holdAccessibilityWrites() {
        guard nashiAccessibilityClientArrived() else { return }
        holdsAccessibilityWrites = true
        invalidate()
    }
    private func releaseAccessibilityWrites() {
        guard nashiAccessibilityClientArrived(), holdsAccessibilityWrites, !releaseScheduled, host?.window != nil else { return }
        releaseScheduled = true
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.releaseScheduled = false
                self.holdsAccessibilityWrites = false
                self.invalidate()
            }
        }
    }
    // Content that is already installed takes the client's value at once.
    func accessibilityClientDidArrive() {
        holdsAccessibilityWrites = false
        changePending = true
        invalidate()
    }
    func rootEnvironment(mounted: Bool = false) -> EnvironmentValues {
        if var environment = inheritedEnvironment {
            environment.servesAccessibilityClient = nashiAccessibilityClientArrived()
            environment.holdsAccessibilityWrites = nashiAccessibilityClientArrived() && holdsAccessibilityWrites
            if let host { environment.take(level: nashiIsElevated(host)) }
            environmentActions.supply(&environment, engine: self)
            return environment
        }
        var environment = EnvironmentValues()
        environment.servesAccessibilityClient = nashiAccessibilityClientArrived()
        environment.holdsAccessibilityWrites = nashiAccessibilityClientArrived() && holdsAccessibilityWrites
        if let host, nashiHasDarkStyle(host) { environment.colorScheme = .dark }
        if let host { environment.take(level: nashiIsElevated(host)) }
        if mounted || host?.window != nil { environment.locale = .current }
        environmentActions.supply(&environment, engine: self)
        return environment
    }

    func render(_ view: any View, in rect: CGRect) {
        if rendering {
            renderRequested = true
            requestedFrame = rect
            return
        }
        rendering = true
        let outer = ViewEngine.drawing
        ViewEngine.drawing = self
        defer { ViewEngine.drawing = outer }
        renderCount += 1
        defer { rendering = false; hasRendered = true }
        var currentView = view
        var currentFrame = rect
        let endPresentationRender = presentation?.beginRender(self, frame: &currentFrame)
        defer { endPresentationRender?() }
        // A target safety measure, not an oracle limit (ViewCore F2): a loop that does not
        // rest gives up the turn and goes on in a later one.
        let passBudget = 1 << 16
        var passes = 0
        let reportPasses = getenv("NASHI_CANVAS_COUNTS") != nil
        repeat {
            let cause: NashiCostPart
            if !hasRendered && passes == 0 { cause = .passInitial }
            else if passes == 0, let step = animation.costPass { cause = step }
            else if timelinePassPending { cause = .passTimeline }
            else if changePending { cause = .passState }
            else { cause = .passLayout }
            timelinePassPending = false
            let cost = NashiCostParts.begin(cause)
            defer { NashiCostParts.end(cost) }
            passes += 1
            renderRequested = false
            requestedFrame = nil
            accessibility.begin(active: nashiAccessibilityClientArrived())
            passFollowsChange = changePending
            changePending = false
            animation.beginPass(followsChange: passFollowsChange)
            if reportPasses {
                let line = "nashi: view pass=\(animation.pass)\n"
                _ = line.withCString { write(STDERR_FILENO, $0, strlen($0)) }
            }
            if let refreshRoot {
                refreshRoot()
                currentView = host?.root ?? currentView
            }
            textEntry.beginPass()
            for image in navigationMenuImages { image.removeFromSuperview() }
            navigationMenuImages.removeAll()
            for layer in colorLayers { layer.removeFromSuperlayer() }
            colorLayers.removeAll()
            // A layer that stays between passes would otherwise gather blurs.
            for layer in blurredLayers { nashiRemoveLayerBlurs(layer) }
            blurredLayers.removeAll()
            keptViews.removeAll()
            for view in indicatorViews { view.stop(); view.removeFromSuperview() }
            indicatorViews.removeAll()
            for container in listContainers { container.removeFromSuperview() }
            listContainers.removeAll()
            for view in formViews { view.removeFromSuperview() }
            formViews.removeAll()
            tapRegions.removeAll()
            coveringBars.removeAll()
            searchInputRegions.removeAll()
            dragRegions.removeAll()
            departures.removeAll()
            fadingParts.removeAll()
            solidColorParts.removeAll()
            framesNeedPasses = false
            let rendered = NashiCostParts.measure(.layout) {
                EvaluationContext.atRoot {
                    let environment = rootEnvironment()
                    let layout = build(currentView, node: root, environment: environment, revision: rootRevision)
                    drawRemainingDepartures()
                    let preferences = layout.render(in: placed(layout.size(currentFrame.size), in: currentFrame, alignment: .center, environment: environment), proposal: currentFrame.size)
                    // Those of content built while drawing, as a geometry reader's, have no layout around.
                    drawRemainingDepartures()
                    return preferences
                }
            }
            if !fadingParts.allSatisfy(\.isHeld) ||
                !solidColorParts.allSatisfy({ $0.layer.backgroundColor == $0.initial }) {
                framesNeedPasses = true
            }
            animation.endPass(of: self)
            finish(root)
            textEntry.endPass()
            systemParts = SystemPartsPreference { rendered[$0]?.value }
            if let host { accessibility.publish(to: host, rightToLeft: host.traitCollection.layoutDirection == .rightToLeft,
                                                 placing: globalRect) }
            environmentActions.apply(rendered, to: self)
            presentation?.apply(rendered, to: self)
            let actions = preferenceActions
            preferenceActions.removeAll()
            for action in actions { action() }
            let updates = updateActions
            updateActions.removeAll()
            for action in updates { action() }
            let listUpdates = listUpdateActions
            listUpdateActions.removeAll()
            for action in listUpdates { action() }
            let removals = removalActions
            removalActions.removeAll()
            for action in removals { action() }
            let deliveries = deliveryActions
            deliveryActions.removeAll()
            for action in deliveries { action() }
            if !deliveryActions.isEmpty { renderRequested = true }
            layoutRounds.endPass(frame: currentFrame)
            if renderRequested {
                currentView = host?.root ?? currentView
                currentFrame = requestedFrame ?? currentFrame
            }
        } while renderRequested && passes < passBudget
        passFollowsChange = false
        if renderRequested { invalidate() }
        releaseAccessibilityWrites()
    }

    private func finish(_ node: ViewNode, measuring: Bool = false) {
        // A measurement never runs the geometry content closure and cannot retire its mounted children.
        if measuring && node.geometry != nil { return }
        node.finishVisits()
        for child in node.orderedChildren.reversed() { finish(child, measuring: measuring) }
    }

    func build(_ view: any View, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var layout = buildContent(view, node: node, environment: environment, revision: revision)
        carryTraits(of: view, node: node, into: &layout)
        // A view around a single other view is the button or image that view is, and as hidden.
        if layout.barButton == nil, node.visited.count == 1, let child = node.children[node.visited.first!] {
            layout.barButton = child.barButton
            layout.isHidden = layout.isHidden || child.isHidden
            layout.isImage = layout.isImage || child.isImage
            layout.isText = layout.isText || child.isText
        }
        if view is any TitleKeepingControl { layout.isText = false }
        noteTransition(of: view, node: node, in: &layout)
        node.barButton = layout.barButton
        node.isHidden = layout.isHidden
        node.isImage = layout.isImage
        node.isText = layout.isText
        return layout
    }

    private func buildContent(_ view: any View, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        node.resetVisits()
        if let container = view as? any ContainerView {
            node.keepsListConditionalSection = isDiscoveringListRows && container is any ListConditionalSection
            if node.dirty || node.childViews == nil || node.inputRevision != revision {
                node.dirty = false
                node.inputRevision = revision
                node.bodyRevision = nextRevision()
                let initial = node.childViews == nil
                node.childViews = EvaluationContext.deferredOwner.withValue(container.deferredClosureOwner) {
                    EvaluationContext.evaluate(on: node) {
                        let children = container.children(in: node)
                        if initial && container.discoversChildrenBeforeLayout {
                            // A dynamically identified collection first discovers its child identities, then
                            // calls its content again; the views of the first call are the ones mounted
                            // (SwiftUI/AppStorage, "The store").
                            for child in children { _ = node.child(child.key) }
                            _ = container.children(in: node)
                        }
                        return children
                    }
                }
            }
            var siblingActions: [[() -> Void]] = []
            var siblingRemovals: [[() -> Void]] = []
            let coveredScreen = navigationScreen?.isVisible == false
            let built = node.childViews!.map { child in
                let position = updatePosition
                let removalStart = removalPosition
                let childNode = node.child(child.key)
                var layout: ViewLayout
                if isDiscoveringListRows, stackAxis.value == nil, !EvaluationContext.overlaysContent.value, singleListRow(child.view) {
                    let revision = node.bodyRevision
                    let deferred = ListDeferredRow(node: childNode) {
                        self.build(child.view, node: childNode, environment: environment, revision: revision)
                    }
                    layout = ViewLayout(count: 1, rowIdentity: ObjectIdentifier(childNode), deferredRow: deferred)
                } else {
                    layout = build(child.view, node: childNode, environment: environment, revision: node.bodyRevision)
                }
                layout = scrollTagged(layout, container: container, child: child, node: childNode, engine: self)
                if container.discoversChildrenBeforeLayout {
                    for index in layout.options.indices where layout.options[index].tag == nil {
                        layout.options[index].tag = child.key.base
                    }
                }
                siblingActions.append(takeUpdates(from: position))
                if coveredScreen { siblingRemovals.append(takeRemovals(from: removalStart)) }
                return layout
            }
            let children = transitioned(built, of: node.childViews!, in: node, container: container, environment: environment)
            for actions in siblingActions.reversed() { appendUpdates(actions) }
            for actions in siblingRemovals.reversed() { appendRemovals(actions) }
            // ViewCore S1 and S3: the implicit vertical layout separates visible children by 8 points.
            let visible = children.filter { $0.count > 0 }
            let count = visible.reduce(0) { $0 + $1.count }
            let overlays = EvaluationContext.overlaysContent.value
            let gaps = CGFloat(max(0, visible.count - 1)) * 8
            let measuredLeaves = visible.reduce(0) { $0 + $1.measurementCount }
            let minimum = overlays ? visible.map(\.minimumHeight).max() ?? 0
                : visible.reduce(gaps) { $0 + $1.minimumHeight }
            let ideal = overlays ? visible.map(\.idealHeight).max() ?? 10
                : (visible.isEmpty ? 10 : visible.reduce(gaps) { $0 + $1.idealHeight })
            if visible.contains(where: { $0.sizing != nil }) {
                var layout = stackLayout(visible.flatMap { $0.members ?? [$0] }, axis: overlays ? nil : false, spacing: nil, alignment: .center, environment: environment)
                layout.isScrollingList = visible.count == 1 && visible[0].isScrollingList
                layout.members = visible.flatMap { $0.members ?? [$0] }
                if isBuildingList { layout.listEntries = visible.flatMap(\.rows) }
                layout.options = visible.flatMap(\.options)
                return layout
            }
            return ViewLayout(count: count, options: visible.flatMap(\.options), members: visible.flatMap { $0.members ?? [$0] }, listEntries: isBuildingList ? visible.flatMap(\.rows) : nil, measuredLeaves: measuredLeaves, minimum: minimum, ideal: ideal, draw: { rect, _ in
                if overlays {
                    var preferences: Preferences = [:]
                    for child in children { merge(&preferences, child.render(in: rect)) }
                    return preferences
                }
                var offset = rect.minY
                var preferences: Preferences = [:]
                let height = count > 0 ? max(0, rect.height - CGFloat(count - 1) * 8) / CGFloat(count) : 0
                for child in children {
                    let childHeight = child.count > 0 ? CGFloat(child.count) * height + CGFloat(child.count - 1) * 8 : 0
                    merge(&preferences, child.render(in: CGRect(x: rect.minX, y: offset, width: rect.width, height: childHeight)))
                    if child.count > 0 { offset += childHeight + 8 }
                }
                return preferences
            })
        }
        if view is EmptyView { return ViewLayout() }
        if let text = view as? Text {
            if let styled = styledTextLayout(text, node: node, environment: environment) { return styled }
            let content = text.resolvedContent(in: environment)
            let resolved = text.resolvedFont(in: environment)
            let color = environment.textMaskColor(own: text.foreground)
            let modifiers = TextLayoutModifiers(text, in: environment)
            var layout = ViewLayout(count: 1, options: [PickerOption(title: content)], sizing: {
                Text.measure(content, font: resolved.font, face: resolved.face, proposal: $0,
                             alignment: environment.multilineTextAlignment, direction: environment.layoutDirection, modifiers: modifiers)
            }, rowIdentity: isBuildingList ? ObjectIdentifier(node) : nil, textSpacing: TextSpacing(font: resolved.font, scale: UIScreen.main.scale), draw: { rect, proposal in
                guard !HiddenLayout.active, let host = self.host, let window = host.window else { return [:] }
                if !content.isEmpty { self.recordRowTextFrame?(rect) }
                self.accessibility.text(content, enabled: environment.isEnabled, in: rect)
                // A part off the screen is cut at whole pixels: a fraction of one would reduce the picture of the text.
                let shown = self.visibleBounds(of: window)
                let scale = window.screen.scale
                let visible = shown.contains(rect) ? rect : rect.intersection(shown)
                    .applying(CGAffineTransform(scaleX: scale, y: scale)).integral
                    .applying(CGAffineTransform(scaleX: 1 / scale, y: 1 / scale))
                if environment.foregroundGradient(own: text.foreground) == nil, !modifiers.decorates {
                    if let picture = Text.picture(content, font: resolved.font, face: resolved.face, rect: rect, visible: visible, color: color, environment: environment, proposal: proposal, modifiers: modifiers) {
                        self.drawPicture(picture, in: visible)
                    }
                } else if !content.isEmpty && !visible.isEmpty {
                    self.drawPicture(in: visible) {
                        Text.image(content, font: resolved.font, face: resolved.face, rect: rect, visible: visible, color: color, environment: environment, proposal: proposal, modifiers: modifiers)
                            .flatMap { environment.paintedText($0, own: text.foreground, visible: visible, mapping: rect) }
                    }
                }
                return [:]
            })
            layout.isText = true
            layout.baselines = { Text.baselines(content, font: resolved.font, face: resolved.face, proposal: $0, alignment: environment.multilineTextAlignment, direction: environment.layoutDirection, modifiers: modifiers) }
            return layout
        }
        if let shape = view as? any Shape {
            var layout = shapeLayout(shape, engine: self, node: node, environment: environment, revision: revision, paint: foregroundPaint(environment), api: "Shape.body")
            layout.rowIdentity = isBuildingList ? ObjectIdentifier(node) : nil
            return layout
        }
        if let color = view as? Color {
            return ViewLayout(count: 1, rowIdentity: isBuildingList ? ObjectIdentifier(node) : nil, draw: { rect, _ in
                if !HiddenLayout.active, let host = self.host {
                    let layer = CALayer()
                    let solidLayer = color.hasFixedCanvasColor ? layer : nil
                    layer.backgroundColor = self.animatedColor(environment.resolved(color.uiColor), of: node,
                                                               solidLayer: solidLayer).cgColor
                    self.accessibility.shape(in: rect)
                    let destination = self.drawingView ?? host
                    layer.frame = destination.convert(rect, from: host.window)
                    destination.layer.addSublayer(layer)
                    self.colorLayers.append(layer)
                }
                return [:]
            }).textless()
        }
        if let special = view as? any LayoutView {
            let discovering = isDiscoveringListRows
            if !(view is any ListSectionView) { isDiscoveringListRows = false }
            defer { isDiscoveringListRows = discovering }
            var layout = special.layout(engine: self, node: node, environment: environment, revision: revision)
            if isBuildingList && layout.members == nil && layout.listEntries == nil && layout.rowIdentity == nil {
                layout.rowIdentity = ObjectIdentifier(node)
            }
            return layout
        }
        return buildBody(view, node: node, environment: environment, revision: revision)
    }

    /// `value` is what `opacity` was shown from, of `target`, for the frames of an opacity on its way.
    func withOpacity(_ opacity: Double, of value: AnimatedValue? = nil, to target: Double = 1, _ draw: () -> Preferences) -> Preferences {
        let inner = fadingParts.count
        let start = colorLayers.count, controlStart = formViews.count, indicatorStart = indicatorViews.count
        let fieldStart = textEntry.drawnCount
        let showing = isRendering && !HiddenLayout.active
        let preferences = noting({ self.withOpacity(opacity, $0) }, draw)
        let alpha = FadingPart.alpha(opacity)
        let fading = value.flatMap { showing && $0.pass == animation.pass && $0.isRunning ? $0 : nil }
        let drawn = fading == nil ? [] : colorLayers.dropFirst(start).map { (layer: $0, base: $0.opacity) }
        for layer in colorLayers.dropFirst(start) { layer.opacity *= alpha }
        // Views fade through their containers, so a control keeps its own alpha.
        for view in formViews.dropFirst(controlStart) where !(view is EffectGroupView) { view.alpha *= CGFloat(alpha) }
        for view in indicatorViews.dropFirst(indicatorStart) { view.alpha *= CGFloat(alpha) }
        for view in textEntry.drawn.dropFirst(fieldStart) { view.alpha *= CGFloat(alpha) }
        if let fading {
            // Only layers that are its alone: views, a fade within, and an effect that has taken them
            // into a picture of its own are drawn by a pass.
            if fadingParts.count > inner || formViews.count > controlStart || indicatorViews.count > indicatorStart
                || textEntry.drawnCount > fieldStart {
                framesNeedPasses = true
            } else {
                fadingParts.append(FadingPart(value: fading, target: target, alpha: alpha, layers: drawn))
            }
        } else {
            for index in fadingParts.indices.dropFirst(inner) { fadingParts[index].outer.append(alpha) }
        }
        return preferences
    }

    /// Places a UIKit control in a private container that covers its layout slot, `rect`, in the view being
    /// drawn, as a list row's. A control may reach beyond its slot's trailing and bottom edges by `overhang`.
    func drawControl(_ control: UIView, in rect: CGRect, overhang: CGSize = .zero) {
        guard !HiddenLayout.active, let host else { return }
        let snapped = pixelAligned(rect)
        let destination = drawingView ?? host
        let container = FormControlContainer(frame: destination.convert(snapped, from: host.window))
        control.frame = CGRect(x: 0, y: 0, width: snapped.width + overhang.width, height: snapped.height + overhang.height)
        // A switch is what a touch hits (ViewBlur `blurred_control_frame_and_hit`). It handles no
        // touch itself, which so reaches the hosting view.
        control.isUserInteractionEnabled = control is UISwitch
        container.isUserInteractionEnabled = control is UISwitch
        container.addSubview(control)
        destination.addSubview(container)
        formViews.append(container)
    }

    /// Layout D2: a view's corners are rounded to the nearest pixel, so that its size in pixels
    /// can differ by one from its own size rounded. A rectangle that is not finite stays as it is.
    func pixelAligned(_ rect: CGRect) -> CGRect {
        guard [rect.minX, rect.minY, rect.maxX, rect.maxY].allSatisfy(\.isFinite) else { return rect }
        let scale = UIScreen.main.scale
        func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let minX = pixel(rect.minX), minY = pixel(rect.minY)
        return CGRect(x: minX, y: minY, width: pixel(rect.maxX) - minX, height: pixel(rect.maxY) - minY)
    }

    func drawColor(_ color: UIColor, in rect: CGRect) {
        guard !HiddenLayout.active, let host else { return }
        let layer = CALayer()
        layer.backgroundColor = color.cgColor
        let destination = drawingView ?? host
        layer.frame = destination.convert(rect, from: host.window)
        destination.layer.addSublayer(layer)
        colorLayers.append(layer)
    }
    /// Draws into a group that is blurred as one, or for an opaque blur part by part. What stays in
    /// the hosting view, as a navigation view does, is blurred by itself.
    func withBlur(_ radius: CGFloat, opaque: Bool, _ draw: () -> Preferences) -> Preferences {
        let start = keptViews.count
        return drawGroup("View.blur(radius:opaque:)", holding: draw) { group, _, stayed in
            var views = stayed
            for view in self.keptViews.dropFirst(start) where !views.contains(view) { views.append(view) }
            var layers = views.map(\.layer)
            if opaque {
                for layer in group.layer.sublayers ?? [] { self.eachPart(layer) { layers.append($0) } }
            } else {
                group.composes = true
                layers.append(group.layer)
            }
            for layer in layers { nashiAddLayerBlur(layer, radius, opaque, opaque ? self.drawnExtent(layer) : nil) }
            self.blurredLayers += layers
        }
    }

    /// Has `layer` paint its contents when they are first read, under the traits current now, by which a
    /// dynamic color is resolved. A command that reads no picture paints none.
    private func paintWhenRead(_ layer: CALayer, _ paint: @escaping @MainActor () -> CGImage?) {
        let traits = UITraitCollection.current
        layer.nashiSetContents {
            MainActor.assumeIsolated {
                var image: CGImage?
                traits.performAsCurrent { image = paint() }
                return image
            }
        }
    }

    /// Paints a path whose coordinates start at `origin`, a point of the window.
    /// `node` keeps the picture for the next time, where the path is its own.
    func drawShape(_ path: Path, paint: ShapePaint, at origin: CGPoint, keepingIn node: ViewNode? = nil) {
        guard let host else { return }
        // Layout D2: a view's corner is rounded to the nearest pixel.
        let scale = UIScreen.main.scale
        let x = (origin.x * scale).rounded() / scale, y = (origin.y * scale).rounded() / scale
        guard let edges = path.paintedEdges(paint.operation) else { return }
        // A rectangle's fill is a plain color layer, composited as a color view is.
        if case .fill(let style) = paint.operation, style.isAntialiased, let color = paint.color,
           let rect = path.soleRectangle {
            if !rect.isEmpty { drawColor(color, in: rect.offsetBy(dx: x, dy: y)) }
            return
        }
        var minX = x + edges.minX, minY = y + edges.minY, maxX = x + edges.maxX, maxY = y + edges.maxY
        // A region larger than the window is rasterized only where the window can show it.
        let window = host.window.map { visibleBounds(of: $0) } ?? host.bounds
        if !(maxX - minX <= window.width && maxY - minY <= window.height) {
            (minX, minY) = (max(minX, window.minX), max(minY, window.minY))
            (maxX, maxY) = (min(maxX, window.maxX), min(maxY, window.maxY))
        }
        minX = (minX * scale).rounded(.down) / scale
        minY = (minY * scale).rounded(.down) / scale
        maxX = (maxX * scale).rounded(.up) / scale
        maxY = (maxY * scale).rounded(.up) / scale
        guard minX < maxX, minY < maxY else { return }
        let region = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        let own = region.offsetBy(dx: -x, dy: -y)
        let rasterize = { [weak node] in
            var kept = node?.shapeRaster
            let drawn = paint.image(of: path, region: own, scale: scale, kept: &kept)
            node?.shapeRaster = kept
            return drawn
        }
        // Coordinates that could overflow in device pixels, which Core Graphics refuses, are painted at
        // once. A fill in one color cannot fail or call the app.
        let bounded = [edges.minX, edges.minY, edges.maxX, edges.maxY, x, y].allSatisfy({ abs($0) < 1e100 })
        if bounded, case .fill = paint.operation, paint.color != nil, paint.gradient == nil {
            drawPicture(LazyPicture(scale: scale) {
                guard let image = rasterize() else { nashiUnimplemented(paint.operation.api) }
                return image
            }, in: region)
            return
        }
        let layer = CALayer()
        if bounded {
            paintWhenRead(layer) { rasterize() }
        } else {
            guard let image = rasterize() else { return }
            layer.contents = image
        }
        layer.contentsScale = scale
        let destination = drawingView ?? host
        layer.frame = destination.convert(region, from: host.window)
        destination.layer.addSublayer(layer)
        colorLayers.append(layer)
    }

    func drawImage(_ image: UIImage, in rect: CGRect, scheme: ColorScheme? = nil) {
        guard !HiddenLayout.active, let host else { return }
        // A SwiftUI template takes the foreground style, which this view does not carry.
        guard !image.nashiIsTemplate else { nashiUnimplemented("Image(uiImage:) template rendering") }
        let destination = drawingView ?? host
        let view = UIImageView(image: image)
        if let scheme { view.overrideUserInterfaceStyle = scheme == .dark ? .dark : .light }
        view.layer.frame = destination.convert(rect, from: host.window)
        installImageDrawing(view, in: destination, exposesView: exposesNavigationMenuImage)
    }

    private func installImageDrawing(_ view: UIImageView, in destination: UIView, exposesView: Bool) {
        if exposesView {
            view.isUserInteractionEnabled = false
            destination.addSubview(view)
            navigationMenuImages.append(view)
        } else {
            view.layer.backingView = nil
            destination.layer.addSublayer(view.layer)
        }
        colorLayers.append(view.layer)
    }

    /// As `drawImage`, for a picture at the screen's scale that is painted when its layer is first read.
    func drawPicture(in rect: CGRect, exposesImageView: Bool = false, madeBy paint: @escaping @MainActor () -> UIImage?) {
        guard !HiddenLayout.active, let host else { return }
        let view = UIImageView(image: nil)
        let layer = view.layer
        layer.isOpaque = false
        layer.contentsScale = UIScreen.main.scale
        paintWhenRead(layer) { paint()?.cgImage }
        let destination = drawingView ?? host
        layer.frame = destination.convert(rect, from: host.window)
        installImageDrawing(view, in: destination, exposesView: exposesImageView)
    }

    /// The set's chevron at the trailing edge of a linked list row, pointing away from the leading edge
    /// (PROMPT.md §2.2 item 10). Its box, insets and color are those of the SwiftUI/List/link_mark_* recordings.
    func drawDisclosureMark(in row: CGRect, enabled: Bool, environment: EnvironmentValues) {
        guard !HiddenLayout.active, let host else { return }
        let size = CGSize(width: 7, height: 12)
        let scale = UIScreen.main.scale
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let traits = environment.colorTraits
        let color = UIColor.tertiaryLabel.resolvedColor(with: traits).cgColor
        let mark = SystemIcon.image(named: "chevron.right", weight: .semibold, size: size,
                                    fitting: CGRect(origin: .zero, size: size),
                                    color: enabled ? color : color.copy(alpha: color.alpha / 2)!,
                                    scale: scale, mirrored: rightToLeft)!
        // The recorded insets differ by a pixel between the two directions.
        let x = rightToLeft ? row.minX + 8 / 3 : row.maxX - 7 / 3 - size.width
        let origin = CGPoint(x: (x * scale).rounded() / scale, y: ((row.midY - size.height / 2) * scale).rounded() / scale)
        let destination = drawingView ?? host
        let drawing = CALayer()
        drawing.contents = mark.cgImage
        drawing.contentsScale = mark.scale
        drawing.frame = destination.convert(CGRect(origin: origin, size: size), from: host.window)
        destination.layer.addSublayer(drawing)
        colorLayers.append(drawing)
    }

    func drawIndicator(_ image: UIImageView, in rect: CGRect, tint: UIColor?, color: UIColor) {
        guard !HiddenLayout.active, let host else { return }
        let destination = drawingView ?? host
        let snapped = destination.convert(pixelAligned(rect), from: host.window)
        let container = IndicatorContainer(frame: snapped)
        container.layer.anchorPoint = .zero
        container.frame = snapped
        applyTint(tint, to: container)
        let content = IndicatorContainer(frame: container.bounds)
        image.frame = content.bounds
        for spoke in image.layer.sublayers ?? [] { spoke.removeFromSuperlayer() }
        var spokes: [CALayer] = []
        // Eight spokes in proportion to the indicator, the first at the top
        // (SwiftUI/FormControls/control_size_spinner).
        let side = min(rect.width, rect.height)
        for index in 0..<8 {
            let angle = CGFloat(index) * .pi / 4
            let spoke = CALayer()
            spoke.backgroundColor = color.cgColor
            spoke.cornerRadius = side * 0.05
            spoke.bounds = CGRect(x: 0, y: 0, width: side * 0.1, height: side * 0.26)
            spoke.position = CGPoint(x: side / 2 + side * 0.335 * sin(angle), y: side / 2 - side * 0.335 * cos(angle))
            spoke.transform = CATransform3DMakeRotation(angle, 0, 0, 1)
            image.layer.addSublayer(spoke)
            spokes.append(spoke)
        }
        content.addSubview(image)
        container.addSubview(content)
        container.isUserInteractionEnabled = false
        destination.addSubview(container)
        // The untinted recordings stand half a step into the turn (control_size_spinner,
        // SystemFont/dark_picker_progress_points); the tint's shares are those of the strongest spoke as recorded.
        container.animate(spokes, lead: tint == nil ? 0.5 : 0)
        indicatorViews.append(container)
    }

    // Field offsets come from the official Swift ReflectionMirror.swift SPI.
    // Work on an independent value copy; the typed assignment also replaces immutable stored fields.
    private func transformProperties<V>(_ input: V, _ transform: (any DynamicProperty, Int) -> any DynamicProperty) -> V {
        var result = input
        var slot = 0
        _forEachField(of: V.self, options: _EachFieldOptions(rawValue: 1 << 1)) { _, offset, type, _ in
            defer { slot += 1 }
            if let type = type as? any DynamicProperty.Type {
                @MainActor func field<P: DynamicProperty>(_ type: P.Type) {
                    withUnsafeMutablePointer(to: &result) { pointer in
                        let field = UnsafeMutableRawPointer(pointer).advanced(by: offset).assumingMemoryBound(to: P.self)
                        let value = transform(field.pointee, slot)
                        field.pointee = value as! P
                    }
                }
                field(type)
            }
            return true
        }
        return result
    }

    func prepare<V>(_ input: V, node: ViewNode, environment: EnvironmentValues, inputChanged: Bool, path: [Int] = []) -> V {
        transformProperties(input) { value, slot in
            let fieldPath = path + [slot]
            if var property = value as? any MountProperty {
                property.mount(on: node, slot: fieldPath, environment: environment, inputChanged: inputChanged)
                return property as! any DynamicProperty
            }
            if var property = value as? any ExternalMountProperty {
                var storage = node.externalProperties[fieldPath]
                property.mount(environment: environment, storage: &storage, initialRender: !hasRendered, invalidate: { [weak node] in
                    node?.deliverExternalChange(at: fieldPath)
                }, refresh: { node.needsInstallationRefresh = true; node.dirty = true })
                node.externalProperties[fieldPath] = storage
                return property as! any DynamicProperty
            }
            return prepare(value, node: node, environment: environment, inputChanged: inputChanged, path: fieldPath)
        }
    }

    func updated<V>(_ input: V, initial: Bool = false) -> V {
        transformProperties(input) { value, _ in
            var property: any DynamicProperty = value is any MountProperty || value is any ExternalMountProperty ? value : updated(value, initial: initial)
            // An environment-containing property gets an installation update on a copy.
            if initial && containsEnvironmentFields(property) {
                var installation = property
                installation.update()
            }
            property.update()
            return property
        }
    }

    /// Runs the body of a custom view where its input asks for it, and keeps it on its node.
    func evaluateBody<V: View>(_ input: V, node: ViewNode, environment: EnvironmentValues, revision: Int) {
        let changed = node.previous.map { node.changedInput($0, input, revision: revision) } ?? true
        // Equal view inputs keep the last evaluated value. A local state or environment
        // invalidation reevaluates that value rather than an input suppressed by equality.
        let evaluatedInput = !changed && input is any Equatable ? (node.previous as? V ?? input) : input
        let mounted = prepare(evaluatedInput, node: node, environment: environment, inputChanged: node.inputRevision >= 0 && node.inputRevision != revision)
        if node.dirty || node.previous == nil || changed {
            node.bodyRevision = nextRevision()
            node.dirty = false
            let initial = node.previous == nil
            node.previous = evaluatedInput
            node.body = EvaluationContext.evaluate(on: node) {
                let prepared = updated(mounted, initial: initial)
                if !node.externalProperties.values.contains(where: { $0 is any ExternalMountStorage }) { return animation.followingModel(of: node) { NashiCostParts.measure(.bodies) { prepared.body } } }
                return withObservationTracking { NashiCostParts.measure(.bodies) { prepared.body } } onChange: { [weak node] in
                    node?.invalidateObservedProperty()
                }
            }
            node.finishEvaluation()
        }
        node.inputRevision = revision
    }

    private func buildBody<V: View>(_ input: V, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        evaluateBody(input, node: node, environment: environment, revision: revision)
        var layout = build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
        if isBuildingList && layout.members == nil && layout.listEntries == nil { layout.rowIdentity = ObjectIdentifier(node) }
        return layout
    }
}

@MainActor internal final class HostingView: UIView {
    let engine: ViewEngine
    var root: any View {
        didSet {
            engine.rootRevision = engine.nextRevision()
            engine.changePending = true
            engine.invalidate()
        }
    }
    init(root: any View, engine: ViewEngine) {
        self.engine = engine
        self.root = root
        super.init(frame: UIScreen.main.bounds)
        backgroundColor = .systemBackground
        engine.host = self
        nashiKeepDirection(self)
        nashiObserveStyle(self) { [weak engine] in
            engine?.changePending = true
            engine?.invalidate()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardDidChange),
                                               name: NSNotification.Name("NashiKeyboardDidChange"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(accessibilityClientDidArrive),
                                               name: NSNotification.Name("NashiAccessibilityClientDidArrive"), object: nil)
    }
    @objc private func keyboardDidChange() { engine.invalidate() }
    @objc private func accessibilityClientDidArrive() { engine.accessibilityClientDidArrive() }
    required init?(coder: NSCoder) { nashiUnimplemented("HostingView.init(coder:)") }
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        // Hosted navigation handles SwiftUI gestures in this view and takes no touches itself,
        // while its UIKit inputs need direct input and responder focus.
        var view = hit
        while let current = view, !(current is UISwitch), current !== self { view = current.superview }
        // A bar takes the touches over a switch under it.
        if let control = view as? UISwitch, isCovered(control, at: point) { return self }
        guard hit === self || view is UISwitch else { return uncovered(hit, at: point) }
        for region in engine.searchInputRegions.reversed() {
            if let input = region.hitTest(region.convert(point, from: self), with: event),
               input is NavigationSearchFieldContent || input is NavigationSearchCloseButton {
                return input
            }
        }
        return textInputHit(point, with: event)
            ?? uncovered(engine.scrollViewHit(point, from: self, with: event), at: point) ?? hit
    }
    /// `hit`, or this view where `hit` is part of a text input under a bar.
    private func uncovered(_ hit: UIView?, at point: CGPoint) -> UIView? {
        guard let hit, engine.textEntry.drawn.contains(where: { hit.isDescendant(of: $0) && isCovered($0, at: point) })
        else { return hit }
        return self
    }
    private func isCovered(_ view: UIView, at point: CGPoint) -> Bool {
        engine.coveringBars.contains { bar in
            bar.window != nil && !bar.isHidden && !view.isDescendant(of: bar) && liesAbove(bar, view)
                && bar.point(inside: bar.convert(point, from: self), with: nil)
        }
    }
    private func liesAbove(_ view: UIView, _ other: UIView) -> Bool {
        var chain = [other]
        while let parent = chain.last?.superview { chain.append(parent) }
        var branch = view
        while let parent = branch.superview {
            if let index = chain.firstIndex(of: parent), index > 0 {
                return parent.subviews.firstIndex(of: branch)! > parent.subviews.firstIndex(of: chain[index - 1])!
            }
            branch = parent
        }
        return false
    }
    /// The part of a text input of this picture under `point`, the last drawn first.
    private func textInputHit(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        for input in engine.textEntry.drawn.reversed() where isExposed(input, at: point, with: event) {
            if let hit = input.hitTest(input.convert(point, from: self), with: event) { return hit }
        }
        return nil
    }
    /// Whether everything that holds `view` shows it at `point` and lets a touch through to it,
    /// the view of a hosted navigation excepted, and no bar lies over it.
    private func isExposed(_ view: UIView, at point: CGPoint, with event: UIEvent?) -> Bool {
        var current = view
        while current !== self {
            guard !current.isHidden, current.alpha > 0.01,
                  current.isUserInteractionEnabled || current.next is UINavigationController,
                  current.point(inside: current.convert(point, from: self), with: event),
                  let parent = current.superview else { return false }
            current = parent
        }
        return !isCovered(view, at: point)
    }
    private var pressed: ViewEngine.TapRegion?
    /// A finger on a slider's thumb; `anchor` is where its drag began (FormControls memo, "Dragging a slider").
    private var dragging: (region: FormDragRegion, start: CGPoint, anchor: CGFloat?)?
    private let menuHold = MenuHold()
    private var lastTap: (ObjectIdentifier, TimeInterval, Int)?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        engine.presentation?.touchBegan(touch)
        let point = engine.presentation?.layoutPoint(touch.location(in: window)) ?? touch.location(in: window)
        engine.touchList(at: point)
        dragging = engine.dragRegions.first { $0.thumb.contains(point) }.map { ($0, point, nil) }
        if dragging != nil { return }
        pressed = engine.tapRegions.first { $0.count > 0 && $0.contains(point) }
        pressed?.press?(true)
        // A touch that opens a menu is no longer a press, nor a drag of the sheet.
        menuHold.began(touch, at: point, in: engine) { [weak self] in
            self?.pressed?.press?(false)
            self?.pressed = nil
            self?.engine.presentation?.touchCancelled()
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if dragging == nil, let touch = touches.first, engine.presentation?.touchMoved(touch) == true {
            menuHold.cancel()
            pressed?.press?(false)
            pressed = nil
            return
        }
        if dragging != nil, let touch = touches.first {
            dragSlider(to: engine.presentation?.layoutPoint(touch.location(in: window)) ?? touch.location(in: window))
        }
        if let pressed, let touch = touches.first {
            let point = engine.presentation?.layoutPoint(touch.location(in: window)) ?? touch.location(in: window)
            pressed.press?(engine.tapRegions.contains { $0.node == pressed.node && $0.contains(point) })
        }
        if let touch = touches.first { menuHold.moved(engine.presentation?.layoutPoint(touch.location(in: window)) ?? touch.location(in: window)) }
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        engine.presentation?.touchCancelled()
        menuHold.cancel()
        pressed?.press?(false)
        pressed = nil
        endSliderDrag()
    }
    private func dragSlider(to point: CGPoint) {
        guard let drag = dragging else { return }
        if let anchor = drag.anchor {
            if drag.region.width > 0 { drag.region.write(drag.region.fraction + (point.x - anchor) / drag.region.width) }
        } else if UIScrollView.startsDrag(over: abs(point.x - drag.start.x)) {
            dragging?.anchor = point.x
            drag.region.editing(true)
        }
    }
    private func endSliderDrag() {
        let previous = dragging
        dragging = nil
        if previous?.anchor != nil { previous?.region.editing(false) }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if dragging != nil {
            endSliderDrag()
            return
        }
        let previous = pressed
        previous?.press?(false)
        pressed = nil
        if let touch = touches.first, menuHold.ended(touch) { return }
        if let touch = touches.first, engine.presentation?.touchEnded(touch) == true { return }
        guard let touch = touches.first, let previous,
              let region = engine.tapRegions.first(where: { $0.node == previous.node && $0.contains(engine.presentation?.layoutPoint(touch.location(in: window)) ?? touch.location(in: window)) }) else { return }
        let count: Int
        // Times of two clients are on clocks of their own: a tap that seems to come before the last one starts anew.
        if let lastTap, lastTap.0 == region.node, 0...0.3 ~= touch.timestamp - lastTap.1 {
            count = lastTap.2 + 1
        } else { count = 1 }
        if count == region.count {
            lastTap = nil
            region.action.perform()
        } else { lastTap = (region.node, touch.timestamp, count) }
    }
    private var opaque = true
    override var isOpaque: Bool { get { opaque } set { opaque = newValue } }
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { engine.forgetTransitions() } else { engine.hasBeenInWindow = true }
        setNeedsLayout()
        engine.environmentActions.moved(engine)
    }
    override func layoutSubviews() {
        guard let window else { return engine.renderOutsideWindow() }
        let safe = safeAreaInsets
        let bottom = max(safe.bottom, engine.keyboardOverlap(convert(bounds, to: window)))
        let rect = CGRect(x: safe.left, y: safe.top,
                          width: max(0, bounds.width - safe.left - safe.right),
                          height: max(0, bounds.height - safe.top - bottom))
        engine.render(root, in: convert(rect, to: window))
    }
}

@_silgen_name("_NashiAccessibilityClientArrived")
@MainActor
private func nashiAccessibilityClientArrived() -> Bool

@_silgen_name("_NashiKeepDirection")
@MainActor
private func nashiKeepDirection(_ view: UIView)

@_silgen_name("_NashiIsElevated")
@MainActor
private func nashiIsElevated(_ view: UIView) -> Bool

@_silgen_name("_NashiHasDarkStyle")
@MainActor
private func nashiHasDarkStyle(_ view: UIView) -> Bool

@_silgen_name("_NashiObserveStyle")
@MainActor
private func nashiObserveStyle(_ view: UIView, _ handler: @escaping () -> Void)
