// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

/// A shape in a button's label is all that takes a tint so far.
@MainActor internal func requireNoTint(_ environment: EnvironmentValues) {
    guard environment.tint == nil else { nashiUnimplemented("View.tint(_:)") }
}

/// How a shape view paints its path.
internal struct ShapePaint {
    let operation: ShapeOperation
    /// Nil for a gradient.
    let color: UIColor?
    var gradient: ResolvedGradient? = nil
    /// The rectangle of the gradient's unit points, in the path's coordinates.
    var mapping = CGRect.zero
}

private func interfaceStyle(_ environment: EnvironmentValues) -> UITraitCollection {
    UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light)
}

/// `paint` is nil for a style that has no drawing.
@MainActor internal func shapeLayout(_ shape: any Shape, engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int, paint: ShapePaint?, api: String) -> ViewLayout {
    ViewLayout(count: 1, draw: { rect, _ in
        let scale = UIScreen.main.scale
        let width = (rect.width * scale).rounded(.toNearestOrEven) / scale
        let height = (rect.height * scale).rounded(.toNearestOrEven) / scale
        let pathRect = CGRect(x: 0, y: 0, width: width, height: height)
        if node.shapePathInput?.revision != revision || node.shapePathInput?.rect != pathRect {
            node.shapePathInput = (revision, pathRect, shape.path(in: pathRect))
        }
        guard !HiddenLayout.active else { return [:] }
        guard var paint else { nashiUnimplemented(api) }
        paint.mapping = pathRect
        var path = node.shapePathInput!.path
        if environment.layoutDirection == .rightToLeft { path = path.mirrored(width: width) }
        engine.drawShape(path, paint: paint, at: rect.origin)
        return [:]
    }).textless()
}

/// A shape without a fill or a stroke takes the foreground color (Shapes D13), which in the label of
/// an enabled button is the tint (Shapes `pixels_button_foreground`).
@MainActor internal func foregroundPaint(_ environment: EnvironmentValues) -> ShapePaint {
    // A gradient foreground wins over the tint (SwiftUI/Gradients/button_label_foreground).
    if let gradient = environment.foregroundGradient() { return ShapePaint(operation: .fill(FillStyle()), color: nil, gradient: gradient) }
    var color = environment.foregroundColor()
    if environment.isButtonLabel && environment.isEnabled {
        let tint = environment.tint?.uiColor ?? UIColor.systemBlue
        color = tint.resolvedColor(with: interfaceStyle(environment))
    }
    if environment.isButtonLabel && !environment.isEnabled && environment.foregroundPaint == nil { color = environment.resolved(.tertiaryLabel) }
    return ShapePaint(operation: .fill(FillStyle()), color: color)
}

internal nonisolated struct DefaultShapeBody<S: Shape>: View, LayoutView {
    let shape: S
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision, paint: foregroundPaint(environment), api: "Shape.body")
    }
}

internal nonisolated struct PaintedShape<S: Shape, Paint: ShapeStyle>: View, LayoutView, InitialInputRefresh {
    let shape: S
    let paint: Paint
    let fill: FillStyle?
    let stroke: StrokeStyle?
    var requiresInitialRefresh: Bool {
        stroke != nil || shape is RoundedRectangle || shape is Path
    }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let operation = stroke.map { ShapeOperation.stroke($0) } ?? .fill(fill!)
        // A style that has no drawing, a hierarchical one among them, has no paint and traps when drawn.
        let painted = Color(style: paint).map {
            ShapePaint(operation: operation, color: environment.resolved($0.uiColor))
        } ?? shapePaint(paint, operation: operation, environment: environment)
        return shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision, paint: painted, api: operation.api)
    }
}

internal nonisolated struct ContentShapeLayoutView<Content: View, S: Shape>: View, LayoutView {
    let content: Content
    let shape: S
    let eoFill: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.hitShape = { rect in shape.path(in: CGRect(origin: .zero, size: rect.size)) }
            result.hitEvenOdd = eoFill
            result.draw = { rect, proposal in
                let start = engine.tapRegions.count
                let preferences = layout.draw(rect, proposal)
                guard start < engine.tapRegions.count else { return preferences }
                let path = shape.path(in: CGRect(origin: .zero, size: rect.size))
                for index in start..<engine.tapRegions.count {
                    engine.tapRegions[index].masks.append(.init(rect: rect, path: path, evenOdd: eoFill))
                }
                return preferences
            }
            return result
        }
        var result = wrap(child)
        result.members = child.members?.map(wrap)
        return result
    }
}
