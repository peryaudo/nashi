// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

extension _ViewModifier_Content: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let modifier = owner.value!
        let child = engine.build(modifier.modifierContent!, node: node.child(0), environment: environment,
                                 revision: modifier.modifierContentRevision)
        return ViewLayout(count: child.isModifierOutput ? child.count : (child.count == 0 ? 0 : 1), isScrollingList: child.isScrollingList, sizing: child.sizing, measuredLeaves: child.measurementCount, minimum: child.minimumHeight, ideal: child.idealHeight,
                          draw: { child.render(in: $0, proposal: $1) }).withBaselines(of: child)
    }
}

extension ModifiedContent: LayoutView where Content: View, Modifier: ViewModifier {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let environmental = modifier as? any EnvironmentalModifier {
            func resolve<M: EnvironmentalModifier>(_ value: M) -> ViewLayout {
                let previous = node.updateValue as? M
                if previous == nil || !equal(previous!, value, structural: true) ||
                    node.environmentInput.map({ !$0.sameAssignments(as: environment, structural: false) }) != false {
                    node.updateValue = value
                    node.environmentInput = environment
                    node.resolvedModifier = value.resolve(in: environment)
                    node.bodyRevision = engine.nextRevision()
                    if previous == nil && engine.isRendering {
                        engine.enqueueUpdate {
                            let refreshed = value.resolve(in: environment)
                            if !equal(node.resolvedModifier!, refreshed, structural: true) {
                                node.resolvedModifier = refreshed
                                node.bodyRevision = engine.nextRevision()
                                engine.invalidate()
                            }
                        }
                    }
                }
                if node.inputRevision != revision {
                    node.inputRevision = revision
                    node.bodyRevision = engine.nextRevision()
                }
                return engine.build(ModifiedContent<Content, M.ResolvedModifier>(content: content, modifier: node.resolvedModifier as! M.ResolvedModifier), node: node.child(0), environment: environment, revision: node.bodyRevision)
            }
            return resolve(environmental)
        }
        if let attached = modifier as? AccessibilityAttachmentModifier { return attached.layout(content, engine: engine, node: node, environment: environment, revision: revision) }
        // A modifier whose body is the content placeholder has no separate body to evaluate.
        if Modifier.Body.self == Modifier.Content.self {
            return engine.build(content, node: node.child(0), environment: environment, revision: revision)
        }
        let mounted = engine.prepare(modifier, node: node, environment: environment, inputChanged: node.inputRevision >= 0 && node.inputRevision != revision)
        node.modifierContent = content
        node.modifierContentRevision = revision
        let previous = node.previous as? Self
        let changed = previous.map { node.changedInput($0.modifier, modifier, revision: revision) } ?? true
        if node.dirty || changed {
            node.dirty = false
            node.bodyRevision = engine.nextRevision()
            node.body = EvaluationContext.evaluate(on: node) {
                engine.updated(mounted, initial: previous == nil).body(content: _ViewModifier_Content<Modifier>(owner: node.modifierOwner))
            }
            node.finishEvaluation()
        }
        node.previous = self
        node.inputRevision = revision
        var layout = engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
        // A wrapper returning only the content group exposes its members to the outer layout.
        // Within a wrapper containing siblings, the placeholder occupies a single slot.
        if layout.count == 1 { layout.count = layout.measurementCount }
        layout.isModifierOutput = true
        return layout
    }
}

internal nonisolated struct PreferenceView<Content: View, Key: PreferenceKey>: View, LayoutView {
    let content: Content
    let value: Key.Value
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let finish = result.finish
        let count = max(1, result.count)
        result.finish = { preferences in
            var preferences = finish(preferences)
            var combined = value
            for _ in 1..<count { Key.reduce(value: &combined, nextValue: { value }) }
            let members = count > 1 ? Array(repeating: value as Any, count: count) : nil
            preferences[ObjectIdentifier(Key.self)] = PreferenceValue(value: combined, individualValues: members, defaultValue: { Key.defaultValue }) { lhs, rhs in
                var lhs = lhs as! Key.Value
                Key.reduce(value: &lhs, nextValue: { rhs as! Key.Value })
                return lhs
            }
            return preferences
        }
        return result
    }
}
internal nonisolated struct PreferenceObserver<Content: View, Key: PreferenceKey>: View, LayoutView where Key.Value: Equatable {
    let content: Content
    let action: (Key.Value) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        let finish = result.finish
        result.finish = { preferences in
            let preferences = finish(preferences)
            let values: [Key.Value]
            if let preference = preferences[ObjectIdentifier(Key.self)] {
                values = preference.individualValues?.map { $0 as! Key.Value } ?? [preference.value as! Key.Value]
            } else {
                values = [Key.defaultValue]
            }
            let previous = node.preference as? [Key.Value] ?? []
            node.preference = values
            for (index, value) in values.enumerated() {
                if index >= previous.count || previous[index] != value {
                    engine.enqueuePreference { action(value) }
                }
            }
            return preferences
        }
        return result
    }
}
internal struct AxisConstraint {
    var minimum: CGFloat? = nil
    var ideal: CGFloat? = nil
    var maximum: CGFloat? = nil
    var fixed: CGFloat? = nil

    func proposal(_ offered: CGFloat) -> CGFloat {
        if let fixed { return fixed }
        let value = offered.isNaN || offered == .greatestFiniteMagnitude ? ideal ?? offered : offered
        if value.isNaN { return value }
        return min(max(value, minimum ?? 0), maximum ?? .infinity)
    }

    func answer(_ offered: CGFloat, child: CGFloat) -> CGFloat {
        if let fixed { return fixed }
        if offered.isNaN || offered == .greatestFiniteMagnitude { return min(max(child, minimum ?? 0), maximum ?? .infinity) }
        let bounded = proposal(offered)
        switch (minimum, maximum) {
        case (.some, .some): return bounded
        case (.some, nil): return max(child, minimum!)
        case (nil, .some): return min(max(child, bounded), maximum!)
        case (nil, nil): return child
        }
    }
}

internal enum LayoutOperation {
    case frame(AxisConstraint, AxisConstraint, Alignment)
    case padding(EdgeInsets)
    case aspect(CGFloat?, ContentMode)
    case hidden
    case safe(SafeAreaRegions, Edge.Set)
}

internal nonisolated struct LayoutModifierView<Content: View>: View, LayoutView, InitialInputRefresh {
    let content: Content
    let operation: LayoutOperation
    var requiresInitialRefresh: Bool {
        if case .frame = operation { return true }
        return false
    }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func applyToMembers(_ transform: @MainActor (ViewLayout) -> ViewLayout) -> ViewLayout {
            guard let members = child.members, members.count > 1 else { return transform(child) }
            let modified = members.map(transform)
            let axis = EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false
            var layout = stackLayout(modified, axis: axis, spacing: nil, alignment: .center, environment: environment)
            layout.members = modified
            return layout
        }
        switch operation {
        case let .frame(x, y, alignment):
            return applyToMembers { child in
                @MainActor func childSize(_ offer: CGSize) -> CGSize {
                    child.size(CGSize(width: x.proposal(offer.width), height: y.proposal(offer.height)))
                }
                return ViewLayout(count: child.count, sizing: { offer in
                    let size = childSize(offer)
                    return CGSize(width: x.answer(offer.width, child: size.width), height: y.answer(offer.height, child: size.height))
                }, zeroSpacingEdges: engine.isBuildingList && child.spacer ? child.zeroSpacingEdges : [], draw: { rect, proposal in
                    child.render(in: placed(childSize(rect.size), in: rect, alignment: alignment, environment: environment),
                                 proposal: CGSize(width: x.proposal(proposal.width), height: y.proposal(proposal.height)))
                }).withBaselines(of: child) { placed(childSize($0), in: CGRect(origin: .zero, size: $0), alignment: alignment, environment: environment) }
            }
        case let .padding(insets):
            let left = environment.layoutDirection == .rightToLeft ? insets.trailing : insets.leading
            let horizontal = insets.leading + insets.trailing
            let vertical = insets.top + insets.bottom
            return applyToMembers { child in
                ViewLayout(count: child.count, sizing: { offer in
                    let size = child.size(CGSize(width: max(0, offer.width - horizontal), height: max(0, offer.height - vertical)))
                    return CGSize(width: max(0, size.width + horizontal), height: max(0, size.height + vertical))
                }, textSpacing: insets.top == 0 && insets.bottom == 0 ? child.textSpacing : nil, draw: { rect, proposal in
                    child.render(in: CGRect(x: rect.minX + left, y: rect.minY + insets.top,
                                            width: max(0, rect.width - horizontal), height: max(0, rect.height - vertical)),
                                 proposal: CGSize(width: max(0, proposal.width - horizontal), height: max(0, proposal.height - vertical)))
                }).withBaselines(of: child) { CGRect(x: left, y: insets.top, width: max(0, $0.width - horizontal), height: max(0, $0.height - vertical)) }
            }
        case let .aspect(ratio, mode):
            let ideal = child.size(CGSize(width: CGFloat.nan, height: CGFloat.nan))
            let aspect = ratio ?? (ideal.height > 0 ? ideal.width / ideal.height : 1)
            func proposed(_ offer: CGSize) -> CGSize {
                guard aspect.isFinite && aspect > 0 else { return offer }
                let absentWidth = offer.width.isNaN || offer.width == .greatestFiniteMagnitude
                let absentHeight = offer.height.isNaN || offer.height == .greatestFiniteMagnitude
                if absentWidth && absentHeight { return ideal }
                if absentWidth && !absentHeight { return CGSize(width: offer.height * aspect, height: offer.height) }
                if absentHeight && !absentWidth { return CGSize(width: offer.width, height: offer.width / aspect) }
                let w = absentWidth ? ideal.width : offer.width
                let h = absentHeight ? ideal.height : offer.height
                let height = mode == .fit ? min(w / aspect, h) : max(w / aspect, h)
                return CGSize(width: height * aspect, height: height)
            }
            return ViewLayout(count: child.count, sizing: { child.size(proposed($0)) },
                              draw: { child.render(in: $0, proposal: proposed($1)) }).withBaselines(of: child)
        case .hidden:
            return ViewLayout(barButton: child.barButton, isHidden: true, count: child.count, options: child.options, sizing: child.size, spacer: child.spacer, zeroSpacingEdges: child.zeroSpacingEdges, textSpacing: child.textSpacing, draw: { rect, proposal in
                HiddenLayout.$active.withValue(true) { child.render(in: rect, proposal: proposal) }
            }).withBaselines(of: child)
        case let .safe(regions, edges):
            return ViewLayout(count: child.count, options: child.options, sizing: child.size, spacer: child.spacer, zeroSpacingEdges: child.zeroSpacingEdges, textSpacing: child.textSpacing, draw: { rect, proposal in
                guard let host = engine.host, host.window != nil || engine.detachedSheetInsets != nil else { return child.render(in: rect, proposal: proposal) }
                let area = engine.safeArea(of: host)
                let container = regions.contains(.container)
                guard container || regions.contains(.keyboard) && area.keyboard > area.container.bottom else { return child.render(in: rect, proposal: proposal) }
                let bounds = area.frame
                let safe = area.container
                var expanded = rect
                if container, edges.contains(.top), rect.minY <= bounds.minY + safe.top {
                    expanded.origin.y = bounds.minY
                    expanded.size.height += rect.minY - bounds.minY
                }
                // Under a keyboard the bottom moves only for a modifier that names its region.
                let covered = area.keyboard > safe.bottom
                if edges.contains(.bottom), !covered || regions.contains(.keyboard),
                   rect.maxY >= bounds.maxY - area.insets(endingAt: rect.maxY).bottom {
                    let kept = container ? 0 : safe.bottom
                    let maxY = kept > 0 ? max(rect.maxY, bounds.maxY - kept) : bounds.maxY
                    expanded.size.height = maxY - expanded.minY
                }
                if container, edges.contains(.leading), rect.minX <= bounds.minX + safe.left {
                    expanded.origin.x = bounds.minX
                    expanded.size.width += rect.minX - bounds.minX
                }
                if container, edges.contains(.trailing), rect.maxX >= bounds.maxX - safe.right {
                    expanded.size.width = bounds.maxX - expanded.minX
                }
                // A view takes the larger area in the dimensions it grows in, and stays where it is in the others.
                let size = child.size(expanded.size)
                let resting = child.size(rect.size)
                let x = size.width == resting.width ? rect.midX : expanded.midX
                let y = size.height == resting.height ? rect.midY : expanded.midY
                return child.render(in: CGRect(x: x - size.width / 2, y: y - size.height / 2, width: size.width, height: size.height))
            }).withBaselines(of: child)
        }
    }
}

internal nonisolated struct LayeredLayoutView<Content: View, Background: View>: View, LayoutView {
    let content: Content
    let background: Background
    let alignment: Alignment
    var inFront = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func layered(_ base: ViewLayout, memberIndex: Int) -> ViewLayout {
            let layer = EvaluationContext.overlaysContent.withValue(true) {
                stackAxis.$value.withValue(nil) {
                    engine.build(background, node: node.child(memberIndex + 1), environment: environment, revision: revision)
                }
            }
            return ViewLayout(count: base.count, options: base.options, isScrollingList: base.isScrollingList, sizing: base.size, spacer: base.spacer, zeroSpacingEdges: base.zeroSpacingEdges, textSpacing: base.textSpacing, draw: { rect, proposal in
                let layerRect = placed(layer.size(rect.size), in: rect, alignment: alignment, environment: environment)
                if inFront {
                    var preferences = base.render(in: rect, proposal: proposal)
                    merge(&preferences, layer.render(in: layerRect, proposal: rect.size))
                    return preferences
                }
                var preferences = layer.render(in: layerRect, proposal: rect.size)
                let contentPreferences = base.render(in: rect, proposal: proposal)
                if base.isScrollingList {
                    // A list contributes its default for keys produced only by its background.
                    for key in Array(preferences.keys) where contentPreferences[key] == nil {
                        guard var preference = preferences[key] else { continue }
                        preference.value = preference.reduce(preference.value, preference.defaultValue())
                        preference.individualValues = nil
                        preferences[key] = preference
                    }
                }
                merge(&preferences, contentPreferences)
                return preferences
            }).withBaselines(of: base)
        }
        if let members = child.members, inFront || members.count > 1 {
            let decorated = members.enumerated().map { layered($0.element, memberIndex: $0.offset) }
            let axis = inFront ? stackAxis.value : (EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false)
            var result = stackLayout(decorated, axis: axis, spacing: nil, alignment: .center, environment: environment)
            result.members = decorated
            result.options = decorated.flatMap(\.options)
            result.barButton = child.barButton
            return result
        }
        var result = layered(child, memberIndex: 0)
        result.barButton = child.barButton
        result.isImage = child.isImage
        return result
    }
}

internal nonisolated struct StyleLayoutView<Content: View, Style: ShapeStyle>: View, LayoutView {
    let content: Content
    let style: Style
    let edges: Edge.Set
    var inFront = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard let color = Color(style: style) else {
            return styledLayout(engine: engine, node: node, environment: environment, revision: revision)
        }
        return LayeredLayoutView(content: content, background: color.ignoresSafeArea(edges: edges), alignment: .center, inFront: inFront)
            .layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}

// Update actions run after the preferences of the newly rendered tree.
internal nonisolated struct AppearanceView<Content: View>: View, LayoutView {
    let content: Content
    let appear: (() -> Void)?
    let disappear: (() -> Void)?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let position = engine.updatePosition
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if engine.isRendering {
            node.isAppearanceNode = true
            let visible = result.count > 0 && (engine.navigationScreen?.isVisible ?? true)
            if visible && node.updateValue == nil {
                node.updateValue = true
                if let appear {
                    let nested = result.count > 1 ? engine.takeUpdates(from: position) : []
                    engine.enqueueUpdate(appear)
                    engine.appendUpdates(nested)
                    // A searchable navigation list presents its shell before
                    // realizing rows beneath an enclosing appearance action.
                    if result.isScrollingList, let screen = engine.navigationScreen,
                       screen.hasUnrealizedList, screen.search != nil || environment[SearchConfigurationKey.self] != nil {
                        screen.defersSearchRowPresentation = true
                    }
                }
            } else if !visible && node.updateValue != nil {
                node.updateValue = nil
                if let removal = node.removal { engine.enqueueRemoval(removal) }
            }
            node.removal = visible ? disappear : nil
        }
        return result
    }
}

internal nonisolated struct ChangeView<Content: View, Value: Equatable>: View, LayoutView {
    let content: Content
    let value: Value
    let initial: Bool
    let usesPreviousAction: Bool
    let action: (Value, Value) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if engine.isRendering {
            let previous = node.updateValue as? Self
            node.updateValue = self
            if let previous {
                if previous.value != value {
                    let callback = usesPreviousAction ? previous.action : action
                    engine.enqueueUpdate { callback(previous.value, value) }
                }
            } else if initial {
                engine.enqueueUpdate { action(value, value) }
            }
        }
        return result
    }
}

private final class ReceiveStorage<P: Publisher> where P.Failure == Never {
    var publisher: P
    var action: (P.Output) -> Void
    var subscription: AnyCancellable?
    init(publisher: P, action: @escaping (P.Output) -> Void) {
        self.publisher = publisher
        self.action = action
    }
}

internal nonisolated struct ReceiveView<Content: View, P: Publisher>: View, LayoutView where P.Failure == Never {
    let content: Content
    let publisher: P
    let action: (P.Output) -> Void
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard engine.isRendering else { return result }
        let storage: ReceiveStorage<P>
        if let previous = node.updateValue as? ReceiveStorage<P> {
            storage = previous
            storage.action = action
            if node.inputRevision != revision && !equal(storage.publisher, publisher, structural: true) {
                storage.subscription?.cancel()
                storage.subscription = nil
                storage.publisher = publisher
            }
        } else {
            storage = ReceiveStorage(publisher: publisher, action: action)
            node.updateValue = storage
            node.removal = { storage.subscription?.cancel() }
        }
        node.inputRevision = revision
        if storage.subscription == nil {
            storage.subscription = publisher.sink { [weak storage, weak engine] value in
                guard let storage else { return }
                if Thread.isMainThread {
                    MainActor.assumeIsolated {
                        if let engine, engine.isRendering {
                            engine.enqueueDelivery { storage.action(value) }
                        } else { storage.action(value) }
                    }
                } else { storage.action(value) }
            }
        }
        return result
    }
}

extension EquatableView: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let previous = node.updateValue as? Content {
            if node.inputRevision != revision {
                let first = !node.hasComparedInputs
                node.hasComparedInputs = true
                if first || _isPOD(Content.self) || previous != content {
                    node.updateValue = content
                    node.bodyRevision = engine.nextRevision()
                }
            }
        } else {
            node.updateValue = content
            node.bodyRevision = engine.nextRevision()
        }
        node.inputRevision = revision
        return engine.build(node.updateValue as! Content, node: node.child(0), environment: environment, revision: node.bodyRevision)
    }
}


internal nonisolated enum TapAction {
    case button(@MainActor () -> Void)
    case gesture(() -> Void)
    @MainActor func perform() {
        switch self {
        case .button(let action): action()
        case .gesture(let action): action()
        }
    }
}

internal nonisolated struct TapLayoutView<Content: View>: View, LayoutView {
    let content: Content
    let count: Int
    let action: TapAction
    let isButton: Bool
    var tintsShapes = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var labelEnvironment = environment
        if isButton { labelEnvironment.multilineTextAlignment = .center }
        if tintsShapes { labelEnvironment.isButtonLabel = true }
        var child = engine.build(content, node: node.child(0), environment: labelEnvironment, revision: revision)
        if isButton, let members = child.members {
            child = stackLayout(members, axis: true, spacing: nil, alignment: .center, environment: labelEnvironment)
        }
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.draw = { rect, proposal in
                let preferences = engine.accessibility.button(isButton, enabled: environment.isEnabled, in: rect) { layout.draw(rect, proposal) }
                if environment.isEnabled && count > 0 && !rect.isEmpty && !HiddenLayout.active {
                    let masks = layout.hitShape.map {
                        [ViewEngine.HitMask(rect: rect, path: $0(rect), evenOdd: layout.hitEvenOdd)]
                    } ?? []
                    engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: rect, count: count, action: action, masks: masks))
                }
                return preferences
            }
            return result
        }
        if isButton {
            // Only `Button` tints the shapes of its label; a navigation link does not.
            let button = tintsShapes ? BarButton(isText: Content.self == Text.self, isImage: child.isImage) : nil
            if child.count == 0 {
                return ViewLayout(barButton: button, count: 1, sizing: { _ in .zero }, zeroSpacingEdges: .all).textless()
            }
            child.barButton = button
            child.count = 1
        } else if let members = child.members {
            child.members = members.map(wrap)
        }
        return wrap(child)
    }
}

internal nonisolated struct BlurLayoutView<Content: View>: View, LayoutView {
    let content: Content
    let radius: CGFloat
    let opaque: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard radius != 0 else { return child }
        func mark(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.draw = { rect, proposal in
                engine.withBlur(radius, opaque: opaque, in: rect) { layout.draw(rect, proposal) }
            }
            result.members = layout.members?.map(mark)
            return result
        }
        return mark(child)
    }
}

internal nonisolated struct AppearanceEffectView<Content: View>: View, LayoutView {
    enum Effect {
        case animation(Animation?), disabled(Bool), flips(Bool), offset(CGSize), opacity(Double)
    }
    let content: Content
    let effect: Effect
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var next = environment
        if case let .disabled(disabled) = effect { next.isEnabled = next.isEnabled && !disabled }
        let child = engine.build(content, node: node.child(0), environment: next, revision: revision)
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.members = layout.members?.map(wrap)
            result.draw = { rect, proposal in
                switch effect {
                case let .offset(distance):
                    let x = environment.layoutDirection == .rightToLeft ? -distance.width : distance.width
                    return layout.draw(rect.offsetBy(dx: x, dy: distance.height), proposal)
                case let .opacity(value):
                    return engine.withOpacity(value) { layout.draw(rect, proposal) }
                default:
                    return layout.draw(rect, proposal)
                }
            }
            return result
        }
        return wrap(child)
    }
}
