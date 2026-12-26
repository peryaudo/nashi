// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

/// How a shape view paints its path.
internal struct ShapePaint {
    let operation: ShapeOperation
    /// Nil for a gradient.
    let color: UIColor?
    var gradient: ResolvedGradient? = nil
    /// The rectangle of the gradient's unit points, in the path's coordinates.
    var mapping = CGRect.zero
}

/// `paint` is nil for a style that has no drawing.
@MainActor internal func shapeLayout(_ shape: any Shape, engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int, paint: ShapePaint?, api: String) -> ViewLayout {
    ViewLayout(count: 1, sizing: (shape as? any SizedShape)?.viewSizing, draw: { rect, _ in
        let aligned = engine.pixelAligned(rect)
        let pathRect = CGRect(origin: .zero, size: aligned.size)
        if node.shapePathInput?.revision != revision || node.shapePathInput?.rect != pathRect {
            node.shapePathInput = (revision, pathRect, shape.path(in: pathRect))
        }
        guard !HiddenLayout.active else { return [:] }
        guard var paint else { nashiUnimplemented(api) }
        paint.mapping = pathRect
        var (path, drawn) = strokeDrawing(of: shape, in: pathRect, paint: paint) ?? (node.shapePathInput!.path.drawnOutline, paint)
        (path, drawn) = cheaperStroke(of: path, continuous: node.shapePathInput!.path.hasContinuousCorners, paint: drawn)
        if environment.layoutDirection == .rightToLeft { path = path.mirrored(width: pathRect.width) }
        engine.accessibility.shape(in: rect)
        engine.drawShape(path, paint: engine.animatedPaint(drawn, of: node), at: aligned.origin, keepingIn: node)
        return [:]
    }).textless()
}

/// A shape without a fill or a stroke takes the foreground color (Shapes D13), which in the label of
/// a button is its style's (Shapes `pixels_button_foreground`, SwiftUI/Buttons), unless a style
/// names another.
@MainActor internal func foregroundPaint(_ environment: EnvironmentValues) -> ShapePaint {
    if let painted = gradientForegroundPaint(environment) { return painted }
    // A button's content color is asked first: the title of a bar's button can have none.
    if environment.foregroundPaint == nil, let color = environment.buttonContent?.color {
        return ShapePaint(operation: .fill(FillStyle()), color: color)
    }
    return ShapePaint(operation: .fill(FillStyle()), color: environment.levelledContentColor())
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
            result.traits.area = nil
            // The shape is met even around content that allows no hit testing.
            result.traits.ignoresHits = false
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
