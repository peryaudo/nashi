// SPDX-License-Identifier: Apache-2.0

// Canvas and GraphicsContext: docs/spec/SwiftUI/Canvas.md. The pixels are in CanvasDrawing.swift.
import Foundation
import Glibc
import CoreGraphics
import UIKit
internal import NashiFontBackend
internal import NashiRuntime

public enum ColorRenderingMode: Equatable, Hashable, Sendable {
    case nonLinear
    case linear
    case extendedLinear
}

public nonisolated struct Canvas<Symbols> where Symbols : View {
    internal let renderer: (inout GraphicsContext, CGSize) -> Void
    internal let closureOwner: WeakNode?

    public nonisolated init(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, rendersAsynchronously: Bool = false,
                            renderer: @escaping (inout GraphicsContext, CGSize) -> Void) where Symbols == EmptyView {
        // Only the gamma-corrected mode is drawn. Presenting at once is one way of rendering asynchronously.
        if colorMode != .nonLinear { nashiUnimplemented("Canvas.init(opaque:colorMode:rendersAsynchronously:renderer:)") }
        self.renderer = renderer
        closureOwner = EvaluationContext.closureOwner
    }
}

extension Canvas: View {}

/// What a canvas last drew, and what it drew it for.
private final class CanvasDrawing {
    let revision: Int
    let size: CGSize
    let scale: CGFloat
    let environment: EnvironmentValues
    let picture: LazyPicture?
    let trials: CanvasTrials
    let paints: CanvasResolvedPaints

    init(revision: Int, size: CGSize, scale: CGFloat, environment: EnvironmentValues, picture: LazyPicture?,
         trials: CanvasTrials, paints: CanvasResolvedPaints) {
        (self.revision, self.size, self.scale, self.environment, self.picture) = (revision, size, scale, environment, picture)
        self.trials = trials
        self.paints = paints
    }
}

extension Canvas: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        ViewLayout(count: 1, draw: { rect, _ in
            guard !HiddenLayout.active else { return [:] }
            let scale = UIScreen.main.scale
            let size = CGSize(width: (rect.width * scale).rounded(.toNearestOrEven) / scale,
                              height: (rect.height * scale).rounded(.toNearestOrEven) / scale)
            var drawing = node.updateValue as? CanvasDrawing
            if node.dirty || drawing?.revision != revision || drawing?.size != size || drawing?.scale != scale
                || drawing?.environment.sameAssignments(as: environment, structural: true) != true {
                // An observed write the renderer makes marks the node again.
                node.dirty = false
                let traits = environment.colorTraits
                let paints = drawing.flatMap { $0.paints.matches(traits) ? $0.paints : nil } ?? CanvasResolvedPaints(traits)
                let surface = CanvasSurface(size: size, scale: scale, trials: drawing?.trials ?? CanvasTrials(), paints: paints)
                var context = GraphicsContext(surface: surface, environment: environment)
                // What the renderer reads redraws the canvas when it changes.
                EvaluationContext.deferredOwner.withValue(closureOwner?.value) {
                    EvaluationContext.evaluate(on: node) {
                        NashiCostParts.measure(.canvas) { renderer(&context, size) }
                    }
                }
                surface.trials.finish()
                paints.finish()
                if getenv("NASHI_CANVAS_COUNTS") != nil {
                    let line = "nashi: canvas pass=\(engine.animation.pass) bitmapTrials=\(surface.bitmapTrials)\n"
                    _ = line.withCString { write(STDERR_FILENO, $0, strlen($0)) }
                }
                drawing = CanvasDrawing(revision: revision, size: size, scale: scale, environment: environment, picture: surface.picture(),
                                       trials: surface.trials, paints: paints)
                node.updateValue = drawing
            }
            if let picture = drawing?.picture { engine.drawPicture(picture, in: CGRect(origin: rect.origin, size: size)) }
            return [:]
        }).textless()
    }
}

@frozen public struct GraphicsContext {
    @usableFromInline internal let surface: CanvasSurface
    @usableFromInline internal var state: CanvasState

    internal init(surface: CanvasSurface, environment: EnvironmentValues) {
        self.surface = surface
        state = CanvasState(environment: environment, bounds: surface.geometry.bounds)
    }

    public var opacity: Double {
        get { state.opacity }
        set { state.opacity = newValue }
    }
    public var blendMode: GraphicsContext.BlendMode {
        get { state.blendMode }
        set { state.blendMode = newValue }
    }
    public var transform: CGAffineTransform {
        get { state.transform }
        set { state.transform = newValue }
    }
    public var clipBoundingRect: CGRect {
        // How far a filter reaches in a mask's bounds is not known.
        guard state.clipBoundsKnown else { nashiUnimplemented("GraphicsContext.clipBoundingRect") }
        guard !state.clipBounds.isNull else { return .null }
        guard state.transform.isInvertible else { nashiUnimplemented("GraphicsContext.clipBoundingRect") }
        return state.clipBounds.applying(state.transform.inverted())
    }
    public mutating func scaleBy(x: CGFloat, y: CGFloat) { state.transform = state.transform.scaledBy(x: x, y: y) }
    public mutating func translateBy(x: CGFloat, y: CGFloat) { state.transform = state.transform.translatedBy(x: x, y: y) }
    public mutating func rotate(by angle: Angle) { state.transform = state.transform.rotated(by: CGFloat(angle.radians)) }
    public mutating func concatenate(_ matrix: CGAffineTransform) { state.transform = matrix.concatenating(state.transform) }
    public mutating func clip(to path: Path, style: FillStyle = FillStyle(), options: GraphicsContext.ClipOptions = GraphicsContext.ClipOptions()) {
        let inverse = options.isInverse("GraphicsContext.clip(to:style:options:)")
        let geometry = surface.geometry
        let device = geometry.device(state.transform)
        // What the path's coverage would trap on traps here.
        if let edges = path.paintedEdges(.fill(style)) {
            geometry.checkFill(of: path, coordinateLimit: max(abs(edges.minX), abs(edges.minY), abs(edges.maxX), abs(edges.maxY)),
                               device: device, region: geometry.pixelBounds)
        }
        if !inverse { state.clipBounds = state.clipBounds.intersection(path.boundingRect.applying(state.transform)) }
        state.clip {
            let mask = geometry.coverage(of: path, .fill(style), device: device, region: geometry.pixelBounds, exact: true)
            return inverse ? mask.map { 255 - $0 } : mask
        }
    }
    public mutating func clipToLayer(opacity: Double = 1, options: GraphicsContext.ClipOptions = GraphicsContext.ClipOptions(), content: (inout GraphicsContext) throws -> Void) rethrows {
        let cost = NashiCostParts.begin(.graphicsLayer)
        defer { NashiCostParts.end(cost) }
        let inverse = options.isInverse("GraphicsContext.clipToLayer(opacity:options:content:)")
        var layer = layerContext()
        let child = layer.surface
        defer { surface.countTrials(in: child) }
        do {
            try NashiCostParts.measure(.canvas, counting: false) { try content(&layer) }
        } catch {
            layer.surface.discard()
            throw error
        }
        let factor = CanvasState.unit(opacity, "GraphicsContext.clipToLayer(opacity:options:content:)")
        // The bounds narrow to the geometry drawn into the layer; an inverted mask leaves them.
        if !inverse {
            state.clipBounds = state.clipBounds.intersection(layer.surface.drawn)
            if layer.surface.drawnThroughFilter { state.clipBoundsKnown = false }
        }
        let geometry = layer.surface.geometry
        let operations = layer.surface.operations
        let narrowing: @MainActor () -> [UInt8] = {
            let cost = NashiCostParts.begin(.graphicsLayer, counting: false)
            defer { NashiCostParts.end(cost) }
            // A mask is widened by whatever is later drawn through it.
            let pixels = CanvasBitmap(geometry, painting: operations, exact: true).pixels()
            var mask = [UInt8](repeating: 0, count: geometry.width * geometry.height)
            for index in mask.indices {
                let value = UInt8((Double(pixels.data[index] >> 24) * factor).rounded())
                mask[index] = inverse ? 255 - value : value
            }
            return mask
        }
        guard layer.surface.held > 0 else { return state.clip(with: narrowing) }
        // Pixels made at their call are not kept in a clip: its mask is made now, with those before.
        nonisolated(unsafe) let before = state.clip
        let values = onMain {
            CanvasClip.narrow(before?.values, by: narrowing())
        }
        state.clip = CanvasClip(nil) { values }
        surface.hold(values.count)
    }
    public mutating func addFilter(_ filter: GraphicsContext.Filter, options: GraphicsContext.FilterOptions = GraphicsContext.FilterOptions()) {
        guard options.rawValue == 0 else { nashiUnimplemented("GraphicsContext.addFilter(_:options:)") }
        state.filters.append(CanvasFilter(filter: filter, transform: state.transform))
    }
    /// A context that draws into a new transparent layer, with this one's transform and clip bounds.
    private func layerContext() -> GraphicsContext {
        var layer = GraphicsContext(surface: CanvasSurface(size: surface.geometry.size, scale: surface.geometry.scale,
                                                            trials: surface.trials, paints: surface.paints),
                                    environment: state.environment)
        layer.state.transform = state.transform
        layer.state.clipBounds = state.clipBounds
        layer.state.clipBoundsKnown = state.clipBoundsKnown
        return layer
    }
    public func drawLayer(content: (inout GraphicsContext) throws -> Void) rethrows {
        let cost = NashiCostParts.begin(.graphicsLayer)
        defer { NashiCostParts.end(cost) }
        var layer = layerContext()
        let child = layer.surface
        defer { surface.countTrials(in: child) }
        do {
            try NashiCostParts.measure(.canvas, counting: false) { try content(&layer) }
        } catch {
            layer.surface.discard()
            throw error
        }
        nonisolated(unsafe) let me = self, drawn = layer.surface
        onMain { me.draw(drawn) }
    }
    public func fill(_ path: Path, with shading: GraphicsContext.Shading, style: FillStyle = FillStyle()) {
        nonisolated(unsafe) let me = self
        onMain { me.draw(path, .fill(style), shading) }
    }
    public func stroke(_ path: Path, with shading: GraphicsContext.Shading, lineWidth: CGFloat = 1) {
        nonisolated(unsafe) let me = self
        onMain { me.draw(path, .stroke(StrokeStyle(lineWidth: lineWidth)), shading) }
    }
    public func stroke(_ path: Path, with shading: GraphicsContext.Shading, style: StrokeStyle) {
        nonisolated(unsafe) let me = self
        onMain { me.draw(path, .stroke(style), shading) }
    }
    public func resolve(_ image: Image) -> GraphicsContext.ResolvedImage {
        nonisolated(unsafe) let environment = state.environment
        return onMain { ResolvedImage(image, environment: environment) }
    }
    public func resolve(_ text: Text) -> GraphicsContext.ResolvedText {
        nonisolated(unsafe) let me = self
        return onMain { ResolvedText(text, environment: me.state.environment) }
    }
    public func draw(_ image: GraphicsContext.ResolvedImage, in rect: CGRect, style: FillStyle = FillStyle()) {
        nonisolated(unsafe) let me = self, drawn = image
        onMain { me.drawImage(drawn, in: rect, style: style) }
    }
    public func draw(_ image: Image, in rect: CGRect, style: FillStyle = FillStyle()) { draw(resolve(image), in: rect, style: style) }
    public func draw(_ image: GraphicsContext.ResolvedImage, at point: CGPoint, anchor: UnitPoint = .center) {
        draw(image, in: CGRect(anchoring: anchor, of: image.size, at: point))
    }
    public func draw(_ image: Image, at point: CGPoint, anchor: UnitPoint = .center) { draw(resolve(image), at: point, anchor: anchor) }
    public func draw(_ text: GraphicsContext.ResolvedText, at point: CGPoint, anchor: UnitPoint = .center) {
        let size = text.measure(in: CGSize(width: CGFloat.infinity, height: .infinity))
        draw(text, in: CGRect(anchoring: anchor, of: size, at: point))
    }
    public func draw(_ text: Text, at point: CGPoint, anchor: UnitPoint = .center) { draw(resolve(text), at: point, anchor: anchor) }
    public func draw(_ text: GraphicsContext.ResolvedText, in rect: CGRect) {
        nonisolated(unsafe) let me = self, drawn = text
        onMain { me.drawText(drawn, in: rect) }
    }
    public func draw(_ text: Text, in rect: CGRect) { draw(resolve(text), in: rect) }

    public struct ResolvedImage {
        internal let image: UIImage
        public let size: CGSize
        public var shading: GraphicsContext.Shading?

        @MainActor internal init(_ source: Image, environment: EnvironmentValues) {
            // A symbol is laid out by its font, and a sampling level changes how the bitmap is read; neither is drawn here.
            guard source.symbol == nil, source.content.interpolation == nil else { nashiUnimplemented("GraphicsContext.resolve(_:)") }
            let found = source.resolvedImage(in: environment)
            // The image's own mode, unless `renderingMode(_:)` sets one.
            let template = source.content.renderingMode.map { $0 == .template } ?? found.nashiIsTemplate
            let picture = !template && found.renderingMode == .alwaysTemplate ? found.withRenderingMode(.alwaysOriginal) : found
            image = source.caps.map {
                picture.resizableImage(withCapInsets: UIEdgeInsets(top: $0.top, left: $0.leading, bottom: $0.bottom, right: $0.trailing),
                                       resizingMode: source.mode == .stretch ? .stretch : .tile)
            } ?? picture
            size = found.size
            shading = template ? .foreground : nil
        }

        public var baseline: CGFloat {
            guard !image.isSymbolImage else { nashiUnimplemented("GraphicsContext.ResolvedImage.baseline") }
            return size.height
        }
    }

    public struct ResolvedText {
        internal let content: String
        internal let font: UIFont
        internal let face: FontFace
        internal let own: ForegroundPaint?
        internal let alignment: TextAlignment
        internal let direction: LayoutDirection
        public var shading: GraphicsContext.Shading = .foreground

        @MainActor internal init(_ text: Text, environment: EnvironmentValues) {
            content = text.oneStyleContent(in: environment, api: "GraphicsContext.resolve(_:)")
            (font, face) = text.resolvedFont(in: environment)
            own = text.foreground
            alignment = environment.multilineTextAlignment
            direction = environment.layoutDirection
        }

        public func measure(in size: CGSize) -> CGSize {
            nonisolated(unsafe) let text = self
            return onMain { Text.measure(text.content, font: text.font, face: text.face, proposal: size, alignment: text.alignment, direction: text.direction) }
        }
        private func baselines(in size: CGSize, _ api: String) -> TextBaselines {
            nonisolated(unsafe) let text = self
            let found = onMain { Text.baselines(text.content, font: text.font, face: text.face, proposal: size, alignment: text.alignment, direction: text.direction) }
            guard let found else { nashiUnimplemented(api) }
            return found
        }
        public func firstBaseline(in size: CGSize) -> CGFloat { baselines(in: size, "GraphicsContext.ResolvedText.firstBaseline(in:)").first }
        public func lastBaseline(in size: CGSize) -> CGFloat { baselines(in: size, "GraphicsContext.ResolvedText.lastBaseline(in:)").last }
    }

    public struct Shading: Sendable {
        internal enum Source: Sendable {
            case color(Color)
            case linear(Gradient, start: CGPoint, end: CGPoint, GradientOptions)
            case radial(Gradient, center: CGPoint, start: CGFloat, end: CGFloat, GradientOptions)
            case conic(Gradient, center: CGPoint, angle: Angle, GradientOptions)
            case style(any ShapeStyle)
            case foreground
        }
        internal let source: Source

        public static func color(_ color: Color) -> GraphicsContext.Shading { Shading(source: .color(color)) }
        public static func color(_ colorSpace: Color.RGBColorSpace = .sRGB, red: Double, green: Double, blue: Double, opacity: Double = 1) -> GraphicsContext.Shading {
            // A shading takes Display P3 components as linear sRGB ones (SwiftUI/Canvas/color_shading_spaces).
            let space: Color.RGBColorSpace = colorSpace == .displayP3 ? .sRGBLinear : colorSpace
            return color(Color(space, red: red, green: green, blue: blue, opacity: opacity))
        }
        public static func color(_ colorSpace: Color.RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) -> GraphicsContext.Shading {
            color(colorSpace, red: white, green: white, blue: white, opacity: opacity)
        }
        public static func linearGradient(_ gradient: Gradient, startPoint: CGPoint, endPoint: CGPoint, options: GraphicsContext.GradientOptions = GraphicsContext.GradientOptions()) -> GraphicsContext.Shading {
            Shading(source: .linear(gradient, start: startPoint, end: endPoint, options))
        }
        public static func radialGradient(_ gradient: Gradient, center: CGPoint, startRadius: CGFloat, endRadius: CGFloat, options: GraphicsContext.GradientOptions = GraphicsContext.GradientOptions()) -> GraphicsContext.Shading {
            Shading(source: .radial(gradient, center: center, start: startRadius, end: endRadius, options))
        }
        public static func conicGradient(_ gradient: Gradient, center: CGPoint, angle: Angle = Angle(), options: GraphicsContext.GradientOptions = GraphicsContext.GradientOptions()) -> GraphicsContext.Shading {
            Shading(source: .conic(gradient, center: center, angle: angle, options))
        }
        public static func style<S>(_ style: S) -> GraphicsContext.Shading where S : ShapeStyle { Shading(source: .style(style)) }
        public static var foreground: GraphicsContext.Shading { Shading(source: .foreground) }
    }

    public struct Filter: Sendable {
        internal enum Kind: Sendable {
            case blur(radius: CGFloat, opaque: Bool)
            case shadow(color: Color, radius: CGFloat, offset: CGSize, blendMode: BlendMode, options: ShadowOptions)
        }
        internal let kind: Kind

        public static func blur(radius: CGFloat, options: GraphicsContext.BlurOptions = GraphicsContext.BlurOptions()) -> GraphicsContext.Filter {
            guard radius.isFinite, radius >= 0, options.rawValue & ~1 == 0 else {
                nashiUnimplemented("GraphicsContext.Filter.blur(radius:options:)")
            }
            return Filter(kind: .blur(radius: radius, opaque: options.contains(.opaque)))
        }
        public static func shadow(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0, blendMode: GraphicsContext.BlendMode = .normal, options: GraphicsContext.ShadowOptions = GraphicsContext.ShadowOptions()) -> GraphicsContext.Filter {
            guard radius.isFinite, radius >= 0, x.isFinite, y.isFinite, options.rawValue & ~15 == 0 else {
                nashiUnimplemented("GraphicsContext.Filter.shadow(color:radius:x:y:blendMode:options:)")
            }
            return Filter(kind: .shadow(color: color, radius: radius, offset: CGSize(width: x, height: y), blendMode: blendMode, options: options))
        }
    }

    @frozen public struct BlendMode: BitwiseCopyable, Equatable, RawRepresentable, Sendable {
        public let rawValue: Int32
        public init(rawValue: Int32) { self.rawValue = rawValue }
        public static var normal: GraphicsContext.BlendMode { BlendMode(rawValue: 0) }
        public static var darken: GraphicsContext.BlendMode { BlendMode(rawValue: 4) }
        public static var multiply: GraphicsContext.BlendMode { BlendMode(rawValue: 1) }
        public static var colorBurn: GraphicsContext.BlendMode { BlendMode(rawValue: 7) }
        public static var plusDarker: GraphicsContext.BlendMode { BlendMode(rawValue: 26) }
        public static var lighten: GraphicsContext.BlendMode { BlendMode(rawValue: 5) }
        public static var screen: GraphicsContext.BlendMode { BlendMode(rawValue: 2) }
        public static var colorDodge: GraphicsContext.BlendMode { BlendMode(rawValue: 6) }
        public static var plusLighter: GraphicsContext.BlendMode { BlendMode(rawValue: 27) }
        public static var overlay: GraphicsContext.BlendMode { BlendMode(rawValue: 3) }
        public static var softLight: GraphicsContext.BlendMode { BlendMode(rawValue: 8) }
        public static var hardLight: GraphicsContext.BlendMode { BlendMode(rawValue: 9) }
        public static var difference: GraphicsContext.BlendMode { BlendMode(rawValue: 10) }
        public static var exclusion: GraphicsContext.BlendMode { BlendMode(rawValue: 11) }
        public static var hue: GraphicsContext.BlendMode { BlendMode(rawValue: 12) }
        public static var saturation: GraphicsContext.BlendMode { BlendMode(rawValue: 13) }
        public static var color: GraphicsContext.BlendMode { BlendMode(rawValue: 14) }
        public static var luminosity: GraphicsContext.BlendMode { BlendMode(rawValue: 15) }
        public static var clear: GraphicsContext.BlendMode { BlendMode(rawValue: 16) }
        public static var copy: GraphicsContext.BlendMode { BlendMode(rawValue: 17) }
        public static var sourceIn: GraphicsContext.BlendMode { BlendMode(rawValue: 18) }
        public static var sourceOut: GraphicsContext.BlendMode { BlendMode(rawValue: 19) }
        public static var sourceAtop: GraphicsContext.BlendMode { BlendMode(rawValue: 20) }
        public static var destinationOver: GraphicsContext.BlendMode { BlendMode(rawValue: 21) }
        public static var destinationIn: GraphicsContext.BlendMode { BlendMode(rawValue: 22) }
        public static var destinationOut: GraphicsContext.BlendMode { BlendMode(rawValue: 23) }
        public static var destinationAtop: GraphicsContext.BlendMode { BlendMode(rawValue: 24) }
        public static var xor: GraphicsContext.BlendMode { BlendMode(rawValue: 25) }
    }

    @frozen public struct ClipOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var inverse: GraphicsContext.ClipOptions { ClipOptions(rawValue: 1) }
    }

    @frozen public struct GradientOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var `repeat`: GraphicsContext.GradientOptions { GradientOptions(rawValue: 1) }
        public static var mirror: GraphicsContext.GradientOptions { GradientOptions(rawValue: 2) }
        public static var linearColor: GraphicsContext.GradientOptions { GradientOptions(rawValue: 4) }
    }

    @frozen public struct FilterOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var linearColor: GraphicsContext.FilterOptions { FilterOptions(rawValue: 1) }
    }

    @frozen public struct BlurOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var opaque: GraphicsContext.BlurOptions { BlurOptions(rawValue: 1) }
        public static var dithersResult: GraphicsContext.BlurOptions { BlurOptions(rawValue: 2) }
    }

    @frozen public struct ShadowOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var shadowAbove: GraphicsContext.ShadowOptions { ShadowOptions(rawValue: 1) }
        public static var shadowOnly: GraphicsContext.ShadowOptions { ShadowOptions(rawValue: 2) }
        public static var invertsAlpha: GraphicsContext.ShadowOptions { ShadowOptions(rawValue: 4) }
        public static var disablesGroup: GraphicsContext.ShadowOptions { ShadowOptions(rawValue: 8) }
    }
}
