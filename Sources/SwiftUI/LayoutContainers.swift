// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

extension GeometryReader: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let owner = closureOwner?.value
        return ViewLayout(count: 1, draw: { rect, _ in
            let insets = engine.geometryInsets(for: rect, environment: environment)
            // `applying` recomputes the size from the corners, which rounds it even under the identity.
            let global = engine.effectTransform.isIdentity ? rect : rect.applying(engine.effectTransform)
            if node.dirty || node.geometry != rect || node.effectGeometry != global || node.updateValue as? EdgeInsets != insets || node.body == nil || node.inputRevision != revision {
                node.dirty = false
                node.inputRevision = revision
                node.bodyRevision = engine.nextRevision()
                node.geometry = rect
                node.effectGeometry = global
                node.updateValue = insets
                let model = engine.animation.modelRect(rect)
                // `applying` rounds the size even under the identity.
                let modelGlobal = engine.effectTransform.isIdentity ? model : model.applying(engine.effectTransform)
                node.body = EvaluationContext.deferredOwner.withValue(owner) {
                    EvaluationContext.evaluate(on: node) { content(GeometryProxy(rect: model, globalRect: engine.globalRect(modelGlobal), safeAreaInsets: insets)) }
                }
            }
            return EvaluationContext.overlaysContent.withValue(true) {
                let child = engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
                return child.render(in: placed(child.size(rect.size), in: rect, alignment: .topLeading, environment: environment))
            }
        })
    }
}

internal func idealDimension(_ value: CGFloat) -> CGFloat {
    value.isNaN || value == .greatestFiniteMagnitude ? 10 : max(0, value)
}

@MainActor internal func placed(_ size: CGSize, in rect: CGRect, alignment: Alignment, environment: EnvironmentValues) -> CGRect {
    if alignment.vertical.baseline != .unaligned { nashiUnimplemented("VerticalAlignment.firstTextBaseline outside a stack") }
    let x = environment.layoutDirection == .rightToLeft ? 1 - alignment.horizontal.fraction : alignment.horizontal.fraction
    return CGRect(x: rect.minX + (rect.width - size.width) * x, y: rect.minY + (rect.height - size.height) * alignment.vertical.fraction, width: size.width, height: size.height)
}

extension Spacer: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let axis = stackAxis.value
        let minimum = minLength ?? 8
        return ViewLayout(count: 1, sizing: { offer in
            func length(_ dimension: CGFloat) -> CGFloat {
                !dimension.isNaN && dimension != .greatestFiniteMagnitude ? max(minimum, dimension) : minimum
            }
            return CGSize(width: axis == false ? 0 : length(offer.width), height: axis == true ? 0 : length(offer.height))
        }, spacer: true, zeroSpacingEdges: .all).textless()
    }
}

internal enum HiddenLayout {
    @TaskLocal static var active = false
}

internal enum stackAxis {
    @TaskLocal static var value: Bool? = nil
}

internal enum dividerAxis {
    @TaskLocal static var value: Bool? = nil
}

/// The distance a stack puts between two views when the app names none.
@MainActor internal func defaultStackGap(_ first: ViewLayout, _ second: ViewLayout, axis: Bool?) -> CGFloat {
    let before = first.zeroSpacingEdges.contains(axis == true ? .trailing : .bottom)
    let after = second.zeroSpacingEdges.contains(axis == true ? .leading : .top)
    if before || after { return 0 }
    if axis == false {
        let previous = first.textSpacing, next = second.textSpacing
        if previous?.leading != nil, let leading = next?.leading {
            let scale = UIScreen.main.scale
            return max(0, (leading * scale).rounded(.up) / scale)
        }
        if let distance = [previous?.below, next?.above].compactMap({ $0 }).max() { return max(0, distance) }
    }
    return 8
}

@MainActor internal func stackLayout(_ children: [ViewLayout], axis: Bool?, spacing: CGFloat?, alignment: Alignment, environment: EnvironmentValues,
                             isLazy: Bool = false) -> ViewLayout {
    let children = children.filter { $0.count > 0 }
    let firstEdge: Edge.Set = axis == true ? .leading : .top
    let lastEdge: Edge.Set = axis == true ? .trailing : .bottom
    var zeroSpacingEdges: Edge.Set = []
    if axis != nil {
        if children.first?.zeroSpacingEdges.contains(firstEdge) == true {
            zeroSpacingEdges.insert(firstEdge)
        }
        if children.last?.zeroSpacingEdges.contains(lastEdge) == true {
            zeroSpacingEdges.insert(lastEdge)
        }
    }
    func gap(after index: Int) -> CGFloat {
        spacing ?? defaultStackGap(children[index], children[index + 1], axis: axis)
    }
    func sizes(_ offer: CGSize) -> ([CGSize], [CGSize], CGSize) {
        guard let axis else {
            let primary = children.filter { !$0.spacer }
            let measured = (primary.isEmpty ? children : primary).map { $0.size(offer) }
            let size = CGSize(width: measured.map(\.width).max() ?? 0, height: measured.map(\.height).max() ?? 0)
            let answers = children.map { $0.size(size) }
            let height = baselineHeight(children, sizes: answers, alignment: alignment) ?? size.height
            return (answers, children.map { _ in size }, CGSize(width: size.width, height: height))
        }
        func main(_ size: CGSize) -> CGFloat { axis ? size.width : size.height }
        func cross(_ size: CGSize) -> CGFloat { axis ? size.height : size.width }
        func make(_ main: CGFloat, _ cross: CGFloat) -> CGSize { axis ? CGSize(width: main, height: cross) : CGSize(width: cross, height: main) }
        let gaps = children.indices.dropLast().map { gap(after: $0) }
        let gapTotal = gaps.reduce(0, +)
        // A lazy stack offers its views no share of its length, and takes the whole width it is offered (Text memo).
        let available = isLazy ? .nan : main(offer)
        let other = cross(offer)
        var remaining = available - gapTotal
        var result = Array(repeating: CGSize.zero, count: children.count)
        var offers = result
        let order = children.indices.sorted {
            if children[$0].spacer != children[$1].spacer { return !children[$0].spacer }
            if children[$0].spacer {
                return main(children[$0].size(make(0, other))) > main(children[$1].size(make(0, other)))
            }
            @MainActor func flexibility(_ index: Int) -> CGFloat {
                let low = main(children[index].size(make(0, other)))
                let high = main(children[index].size(make(.infinity, other)))
                return high - low
            }
            return flexibility($0) < flexibility($1)
        }
        for (rank, index) in order.enumerated() {
            let pending = order[rank...]
            let peers = pending.filter { children[$0].spacer == children[index].spacer }
            let reserved = pending.filter { children[$0].spacer && !children[index].spacer }
                .map { main(children[$0].size(make(0, other))) }.reduce(0, +)
            let share: CGFloat
            if available == .infinity {
                share = .infinity
            } else if available.isFinite && available != .greatestFiniteMagnitude {
                share = max(0, (remaining - reserved) / CGFloat(peers.count))
            } else {
                share = .nan
            }
            offers[index] = make(share, other)
            result[index] = children[index].size(offers[index])
            remaining -= main(result[index])
        }
        let breadth = (axis ? baselineHeight(children, sizes: result, alignment: alignment) : nil) ?? result.map(cross).max() ?? 0
        let fills = isLazy && !other.isNaN && other != .greatestFiniteMagnitude
        // Views that left nothing of the offer are as long as it; summed again they can miss it by a rounding,
        // which a container that takes the answer as its next offer would add to without end.
        let length = remaining == 0 ? available : result.map(main).reduce(gapTotal, +)
        // A lazy stack's length is in whole points; the margin keeps a sum that is whole but for float error.
        return (result, offers, make(isLazy ? (length - 0.001).rounded(.up) : length, fills ? max(breadth, other) : breadth))
    }
    // A layered stack of one view asks what that view asks (FormControls memo, "Rows that contain text").
    let textSpacing = axis == true ? TextSpacing(row: children.compactMap(\.textSpacing),
                                                  onlyTexts: children.allSatisfy { $0.spacer || $0.textSpacing?.leading != nil })
        : axis == nil && children.count == 1 ? children[0].textSpacing : nil
    func frames(_ answers: [CGSize], in rect: CGRect) -> [CGRect] {
        stackFrames(children, sizes: answers, in: rect, axis: axis, alignment: alignment, environment: environment, gap: gap)
    }
    return ViewLayout(count: 1, sizing: { sizes($0).2 }, zeroSpacingEdges: zeroSpacingEdges, textSpacing: textSpacing, draw: { rect, proposal in
        var offer = rect.size
        if axis == true, proposal.height < offer.height { offer.height = proposal.height }
        if axis == false, proposal.width < offer.width { offer.width = proposal.width }
        // Views of equal flexibility share a smaller offer differently than the one they answered.
        if proposal != offer, sizes(proposal).2 == rect.size { offer = proposal }
        let (answers, offers, _) = stackAnswers(sizes, offer: offer, rect: rect, proposal: proposal, horizontal: axis == true)
        return drawStacked(children, in: frames(answers, in: rect), proposals: offers)
    }).withStackBaselines(of: children) { frames(sizes($0).0, in: CGRect(origin: .zero, size: $0)) }
}

extension VStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        return engine.drawingDepartures {
            let child = dividerAxis.$value.withValue(false) {
                stackAxis.$value.withValue(false) {
                    EvaluationContext.overlaysContent.withValue(false) {
                        engine.build(content, node: node.child(0), environment: environment, revision: revision)
                    }
                }
            }
            return stackLayout(child.members ?? [child], axis: false, spacing: spacing, alignment: Alignment(horizontal: alignment, vertical: .center), environment: environment)
        }
    }
}
extension HStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        return engine.drawingDepartures {
            let child = dividerAxis.$value.withValue(true) {
                stackAxis.$value.withValue(true) {
                    EvaluationContext.overlaysContent.withValue(false) {
                        engine.build(content, node: node.child(0), environment: environment, revision: revision)
                    }
                }
            }
            return stackLayout(child.members ?? [child], axis: true, spacing: spacing, alignment: Alignment(horizontal: .center, vertical: alignment), environment: environment)
        }
    }
}
extension ZStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        return engine.drawingDepartures {
            let child = dividerAxis.$value.withValue(nil) {
                stackAxis.$value.withValue(nil) { engine.build(content, node: node.child(0), environment: environment, revision: revision) }
            }
            return stackLayout(child.members ?? [child], axis: nil, spacing: nil, alignment: alignment, environment: environment)
        }
    }
}
