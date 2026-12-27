// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

@MainActor internal final class ViewNode {
    var states: [[Int]: Any] = [:]
    var externalProperties: [[Int]: Any] = [:]
    nonisolated let observedReads = ObservedReads()
    var environments: [[Int]: Any] = [:]
    var refreshedConstants: Set<[Int]> = []
    var constantRangeData: Any?
    var dirty = true
    var needsInstallationRefresh = false
    weak var engine: ViewEngine?
    var previous: (any View)?
    var inputRevision = -1
    var hasComparedInputs = false
    var bodyRevision = -1
    var body: (any View)?
    var children: [AnyHashable: ViewNode] = [:]
    var visited: Set<AnyHashable> = []
    private var visitOrder: [AnyHashable] = []
    private var mountedOrder: [AnyHashable] = []
    var updateValue: Any?
    var animated: AnimatedValue?
    var dismissTarget: DismissTarget?
    var transitions: ContainerTransitions?
    var transition: AnyTransition?
    var resolvedModifier: Any?
    var removal: (() -> Void)?
    var sheet: SheetMount?
    var preference: Any?
    var childViews: [Child]?
    var geometry: CGRect?
    var effectGeometry: CGRect?
    // The other controls' public views, which stay the same from render to render.
    var hostedSwitch: UISwitch?
    var hostedSlider: UISlider?
    var hostedSegments: UISegmentedControl?
    var hostedIndicator: UIImageView?
    var previousSwitchValue: Bool?
    // The engine's render that first drew the switch.
    var switchMountRender: Int?
    var switchHasChanged = false
    var searchSession: SearchSession?
    var listScroll: ListScrollContainer?
    var scrollIdentifier: AnyHashable?
    var listMeasuredSize: CGSize?
    var listMeasuredFrame: CGRect?
    var listRowVisible = false
    var isAppearanceNode = false
    var retiresToolbarLast = false
    var keepsListConditionalSection = false
    var barButton: BarButton?
    var isHidden = false
    var isImage = false
    var isText = false
    var effectTraits = EffectTraits()
    var shapePathInput: (revision: Int, rect: CGRect, path: Path)?
    var shapeRaster: ShapeRaster?
    var imageRaster: ImageRaster?
    // The picture of a `Text` in one style, painted once however often the screen is rendered.
    var textPicture: (key: TextPictureKey, picture: LazyPicture)?
    // That of a `Text` in several styles, with what its pixels follow from.
    var styledTextPicture: Any?
    var environmentInput: EnvironmentValues?
    var environmentOutput: EnvironmentValues?
    var modifierContent: (any View)?
    var modifierContentRevision = -1
    lazy var modifierOwner = WeakNode(self)
    init(engine: ViewEngine?) { self.engine = engine }
    func changedInput(_ previous: Any, _ input: Any, revision: Int) -> Bool {
        guard inputRevision != revision else { return false }
        let changed = !equal(previous, input, structural: !(input is any Equatable) || !hasComparedInputs,
                             firstComparison: hasComparedInputs ? .none : .input)
        hasComparedInputs = true
        return changed
    }
    func finishEvaluation() {
        if needsInstallationRefresh {
            needsInstallationRefresh = false
            dirty = true
            engine?.invalidate()
        }
    }
    nonisolated func invalidateObservedProperty() {
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                for storage in externalProperties.values {
                    (storage as? any ExternalMountStorage)?.observedChange()
                }
                needsInstallationRefresh = true
                inputChanged()
            }
        } else {
            RunLoop.main.perform { [weak self] in self?.invalidateObservedProperty() }
        }
    }
    // A change made off the main thread reaches the view before the task awaiting its maker resumes:
    // the main queue runs this block, and the update with it, ahead of that task.
    nonisolated func deliverExternalChange(at slot: [Int]) {
        if Thread.isMainThread {
            MainActor.assumeIsolated { externalInputChanged(at: slot) }
        } else {
            ExternalChanges.deliver(apply: { [weak self] in self?.externalInputChanged(at: slot) },
                                    draw: { [weak self] in self?.engine?.host?.window?.layoutIfNeeded() })
        }
    }
    private func externalInputChanged(at slot: [Int]) {
        let storage = externalProperties[slot] as? any TransactionalMountStorage
        guard let transaction = storage?.changeTransaction as? Transaction else {
            return inputChanged()
        }
        withTransaction(transaction) {
            if engine?.host?.window != nil { engine?.animation.journal.changedResults() }
            inputChanged()
        }
    }
    // A change of state or of an observed value, as against the target's own reevaluations.
    nonisolated func inputChanged() {
        if Thread.isMainThread {
            MainActor.assumeIsolated { engine?.noteChange() }
            invalidate()
        } else {
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated { self?.inputChanged() }
            }
        }
    }
    nonisolated func invalidate() {
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                dirty = true
                engine?.invalidate()
            }
        } else {
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated { self?.invalidate() }
            }
        }
    }
    func child(_ key: AnyHashable) -> ViewNode {
        if visited.insert(key).inserted { visitOrder.append(key) }
        if let child = children[key] { return child }
        let child = ViewNode(engine: engine)
        children[key] = child
        return child
    }
    func refreshNavigationContent() {
        if previous != nil { dirty = true }
        else { for child in children.values { child.refreshNavigationContent() } }
    }
    // docs/spec/SwiftUI/Sheet.md, "Evaluations at installation".
    func refreshInstalledContent() {
        if previous != nil { if !states.isEmpty { dirty = true } }
        else { for child in children.values { child.refreshInstalledContent() } }
    }
    var navigationBodyRevision: Int {
        guard geometry == nil else { return -1 }
        return visited.reduce(previous == nil ? -1 : bodyRevision) { max($0, children[$1]?.navigationBodyRevision ?? -1) }
    }
    func transferNavigationAppearance() -> [() -> Void] {
        var actions = orderedChildren.reversed().flatMap { $0.transferNavigationAppearance() }
        if isAppearanceNode {
            if let removal { actions.append(removal) }
            removal = nil
            updateValue = nil
        }
        return actions
    }
    func resetVisits() {
        visited.removeAll(keepingCapacity: true)
        visitOrder.removeAll()
    }
    var orderedChildren: [ViewNode] { mountedOrder.compactMap { children[$0] } }
    func finishVisits() {
        for key in mountedOrder.reversed() where !visited.contains(key) {
            if keepsListConditionalSection {
                children[key]?.leaveListViewport()
            } else {
                children[key]?.retire()
            }
        }
        if !keepsListConditionalSection && children.count != visited.count {
            children = children.filter { visited.contains($0.key) }
        }
        mountedOrder = visitOrder
    }
    func leaveListViewport() {
        (updateValue as? any ListViewportObserver)?.leftListViewport()
        for child in orderedChildren.reversed() { child.leaveListViewport() }
        if isAppearanceNode {
            if let removal { engine?.enqueueRemoval(removal) }
            removal = nil
            updateValue = nil
        }
    }
    func retire() {
        let children = retiresToolbarLast ? orderedChildren : Array(orderedChildren.reversed())
        for child in children { child.retire() }
        if let removal { engine?.enqueueRemoval(removal) }
        removal = nil
    }
}

private struct ErasedChildIdentity: Hashable {
    let branch: Int?
    let type: ObjectIdentifier
}

internal struct Child {
    let key: AnyHashable
    let view: any View
}

@MainActor internal protocol ContainerView {
    func children() -> [Child]
    func children(in node: ViewNode) -> [Child]
    var discoversChildrenBeforeLayout: Bool { get }
    var deferredClosureOwner: ViewNode? { get }
}

extension ContainerView {
    var discoversChildrenBeforeLayout: Bool { false }
    var deferredClosureOwner: ViewNode? { nil }
    func children(in node: ViewNode) -> [Child] { children() }
}

extension AnyView: ContainerView {
    @MainActor func children() -> [Child] {
        [Child(key: ErasedChildIdentity(branch: branch, type: ObjectIdentifier(type(of: value))), view: value)]
    }
}
extension Group: ContainerView where Content: View {
    @MainActor func children() -> [Child] { [Child(key: 0, view: content)] }
}
extension TupleView: ContainerView {
    @MainActor func children() -> [Child] {
        Mirror(reflecting: value).children.enumerated().compactMap { index, child in
            (child.value as? any View).map { Child(key: index, view: $0) }
        }
    }
}
extension Optional: ContainerView where Wrapped: View {
    @MainActor func children() -> [Child] {
        map { [Child(key: 0, view: $0)] } ?? []
    }
}
extension ForEach: ContainerView where Content: View {
    @MainActor func children() -> [Child] {
        data.map { element in Child(key: element[keyPath: id], view: content(element)) }
    }
    @MainActor func children(in node: ViewNode) -> [Child] {
        guard constantRange else { return children() }
        if node.constantRangeData == nil { node.constantRangeData = data }
        let original = node.constantRangeData as! Data
        return original.map { element in Child(key: element[keyPath: id], view: content(element)) }
    }
    @MainActor var discoversChildrenBeforeLayout: Bool { true }
    @MainActor var deferredClosureOwner: ViewNode? { closureOwner?.value }
}

extension ForEach: InitialInputRefresh {
    var requiresInitialRefresh: Bool { true }
}

internal nonisolated struct IdentityView<Content: View, ID: Hashable>: View, ContainerView {
    let content: Content
    let id: ID
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func children() -> [Child] { [Child(key: id, view: content)] }
}
