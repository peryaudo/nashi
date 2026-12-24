// SPDX-License-Identifier: Apache-2.0

// Canvas and GraphicsContext: declarations of docs/spec/SwiftUI/Canvas.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public enum ColorRenderingMode: Equatable, Hashable, Sendable {
    case nonLinear
    case linear
    case extendedLinear
}

public nonisolated struct Canvas<Symbols> where Symbols : View {
    public nonisolated init(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, rendersAsynchronously: Bool = false,
                            renderer: @escaping (inout GraphicsContext, CGSize) -> Void) where Symbols == EmptyView {
        nashiUnimplemented("Canvas.init(opaque:colorMode:rendersAsynchronously:renderer:)")
    }
}

extension Canvas: View {
    public var body: some View { return nashiUnimplemented("Canvas.body", returning: EmptyView.self) }
}

@frozen public struct GraphicsContext {
    public var opacity: Double {
        get { nashiUnimplemented("GraphicsContext.opacity") }
        set { nashiUnimplemented("GraphicsContext.opacity") }
    }
    public var blendMode: GraphicsContext.BlendMode {
        get { nashiUnimplemented("GraphicsContext.blendMode") }
        set { nashiUnimplemented("GraphicsContext.blendMode") }
    }
    public var transform: CGAffineTransform {
        get { nashiUnimplemented("GraphicsContext.transform") }
        set { nashiUnimplemented("GraphicsContext.transform") }
    }
    public var clipBoundingRect: CGRect { nashiUnimplemented("GraphicsContext.clipBoundingRect") }
    public mutating func scaleBy(x: CGFloat, y: CGFloat) { nashiUnimplemented("GraphicsContext.scaleBy(x:y:)") }
    public mutating func translateBy(x: CGFloat, y: CGFloat) { nashiUnimplemented("GraphicsContext.translateBy(x:y:)") }
    public mutating func rotate(by angle: Angle) { nashiUnimplemented("GraphicsContext.rotate(by:)") }
    public mutating func concatenate(_ matrix: CGAffineTransform) { nashiUnimplemented("GraphicsContext.concatenate(_:)") }
    public mutating func clip(to path: Path, style: FillStyle = FillStyle(), options: GraphicsContext.ClipOptions = GraphicsContext.ClipOptions()) { nashiUnimplemented("GraphicsContext.clip(to:style:options:)") }
    public mutating func clipToLayer(opacity: Double = 1, options: GraphicsContext.ClipOptions = GraphicsContext.ClipOptions(), content: (inout GraphicsContext) throws -> Void) rethrows { nashiUnimplemented("GraphicsContext.clipToLayer(opacity:options:content:)") }
    public mutating func addFilter(_ filter: GraphicsContext.Filter, options: GraphicsContext.FilterOptions = GraphicsContext.FilterOptions()) { nashiUnimplemented("GraphicsContext.addFilter(_:options:)") }
    public func drawLayer(content: (inout GraphicsContext) throws -> Void) rethrows { nashiUnimplemented("GraphicsContext.drawLayer(content:)") }
    public func fill(_ path: Path, with shading: GraphicsContext.Shading, style: FillStyle = FillStyle()) { nashiUnimplemented("GraphicsContext.fill(_:with:style:)") }
    public func stroke(_ path: Path, with shading: GraphicsContext.Shading, lineWidth: CGFloat = 1) { nashiUnimplemented("GraphicsContext.stroke(_:with:lineWidth:)") }
    public func stroke(_ path: Path, with shading: GraphicsContext.Shading, style: StrokeStyle) { nashiUnimplemented("GraphicsContext.stroke(_:with:style:)") }
    public func resolve(_ image: Image) -> GraphicsContext.ResolvedImage { nashiUnimplemented("GraphicsContext.resolve(_:)") }
    public func resolve(_ text: Text) -> GraphicsContext.ResolvedText { nashiUnimplemented("GraphicsContext.resolve(_:)") }
    public func draw(_ image: GraphicsContext.ResolvedImage, in rect: CGRect, style: FillStyle = FillStyle()) { nashiUnimplemented("GraphicsContext.draw(_:in:style:)") }
    public func draw(_ image: Image, in rect: CGRect, style: FillStyle = FillStyle()) { nashiUnimplemented("GraphicsContext.draw(_:in:style:)") }
    public func draw(_ image: GraphicsContext.ResolvedImage, at point: CGPoint, anchor: UnitPoint = .center) { nashiUnimplemented("GraphicsContext.draw(_:at:anchor:)") }
    public func draw(_ image: Image, at point: CGPoint, anchor: UnitPoint = .center) { nashiUnimplemented("GraphicsContext.draw(_:at:anchor:)") }
    public func draw(_ text: GraphicsContext.ResolvedText, at point: CGPoint, anchor: UnitPoint = .center) { nashiUnimplemented("GraphicsContext.draw(_:at:anchor:)") }
    public func draw(_ text: Text, at point: CGPoint, anchor: UnitPoint = .center) { nashiUnimplemented("GraphicsContext.draw(_:at:anchor:)") }
    public func draw(_ text: GraphicsContext.ResolvedText, in rect: CGRect) { nashiUnimplemented("GraphicsContext.draw(_:in:)") }
    public func draw(_ text: Text, in rect: CGRect) { nashiUnimplemented("GraphicsContext.draw(_:in:)") }

    public struct ResolvedImage {
        public var size: CGSize { nashiUnimplemented("GraphicsContext.ResolvedImage.size") }
        public var baseline: CGFloat { nashiUnimplemented("GraphicsContext.ResolvedImage.baseline") }
        public var shading: GraphicsContext.Shading? {
            get { nashiUnimplemented("GraphicsContext.ResolvedImage.shading") }
            set { nashiUnimplemented("GraphicsContext.ResolvedImage.shading") }
        }
    }

    public struct ResolvedText {
        public var shading: GraphicsContext.Shading {
            get { nashiUnimplemented("GraphicsContext.ResolvedText.shading") }
            set { nashiUnimplemented("GraphicsContext.ResolvedText.shading") }
        }
        public func measure(in size: CGSize) -> CGSize { nashiUnimplemented("GraphicsContext.ResolvedText.measure(in:)") }
        public func firstBaseline(in size: CGSize) -> CGFloat { nashiUnimplemented("GraphicsContext.ResolvedText.firstBaseline(in:)") }
        public func lastBaseline(in size: CGSize) -> CGFloat { nashiUnimplemented("GraphicsContext.ResolvedText.lastBaseline(in:)") }
    }

    public struct Shading: Sendable {
        public static func color(_ color: Color) -> GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.color(_:)") }
        public static func color(_ colorSpace: Color.RGBColorSpace = .sRGB, red: Double, green: Double, blue: Double, opacity: Double = 1) -> GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.color(_:red:green:blue:opacity:)") }
        public static func color(_ colorSpace: Color.RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) -> GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.color(_:white:opacity:)") }
        public static func linearGradient(_ gradient: Gradient, startPoint: CGPoint, endPoint: CGPoint, options: GraphicsContext.GradientOptions = GraphicsContext.GradientOptions()) -> GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.linearGradient(_:startPoint:endPoint:options:)") }
        public static func radialGradient(_ gradient: Gradient, center: CGPoint, startRadius: CGFloat, endRadius: CGFloat, options: GraphicsContext.GradientOptions = GraphicsContext.GradientOptions()) -> GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.radialGradient(_:center:startRadius:endRadius:options:)") }
        public static func conicGradient(_ gradient: Gradient, center: CGPoint, angle: Angle = Angle(), options: GraphicsContext.GradientOptions = GraphicsContext.GradientOptions()) -> GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.conicGradient(_:center:angle:options:)") }
        public static func style<S>(_ style: S) -> GraphicsContext.Shading where S : ShapeStyle { nashiUnimplemented("GraphicsContext.Shading.style(_:)") }
        public static var foreground: GraphicsContext.Shading { nashiUnimplemented("GraphicsContext.Shading.foreground") }
    }

    public struct Filter: Sendable {
        public static func blur(radius: CGFloat, options: GraphicsContext.BlurOptions = GraphicsContext.BlurOptions()) -> GraphicsContext.Filter { nashiUnimplemented("GraphicsContext.Filter.blur(radius:options:)") }
        public static func shadow(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0, blendMode: GraphicsContext.BlendMode = .normal, options: GraphicsContext.ShadowOptions = GraphicsContext.ShadowOptions()) -> GraphicsContext.Filter { nashiUnimplemented("GraphicsContext.Filter.shadow(color:radius:x:y:blendMode:options:)") }
    }

    @frozen public struct BlendMode: BitwiseCopyable, Equatable, RawRepresentable, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { nashiUnimplemented("GraphicsContext.BlendMode.init(rawValue:)") }
        public static var normal: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.normal") }
        public static var darken: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.darken") }
        public static var multiply: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.multiply") }
        public static var colorBurn: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.colorBurn") }
        public static var plusDarker: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.plusDarker") }
        public static var lighten: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.lighten") }
        public static var screen: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.screen") }
        public static var colorDodge: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.colorDodge") }
        public static var plusLighter: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.plusLighter") }
        public static var overlay: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.overlay") }
        public static var softLight: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.softLight") }
        public static var hardLight: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.hardLight") }
        public static var difference: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.difference") }
        public static var exclusion: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.exclusion") }
        public static var hue: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.hue") }
        public static var saturation: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.saturation") }
        public static var color: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.color") }
        public static var luminosity: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.luminosity") }
        public static var clear: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.clear") }
        public static var copy: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.copy") }
        public static var sourceIn: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.sourceIn") }
        public static var sourceOut: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.sourceOut") }
        public static var sourceAtop: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.sourceAtop") }
        public static var destinationOver: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.destinationOver") }
        public static var destinationIn: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.destinationIn") }
        public static var destinationOut: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.destinationOut") }
        public static var destinationAtop: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.destinationAtop") }
        public static var xor: GraphicsContext.BlendMode { nashiUnimplemented("GraphicsContext.BlendMode.xor") }
    }

    @frozen public struct ClipOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { nashiUnimplemented("GraphicsContext.ClipOptions.init(rawValue:)") }
        public static var inverse: GraphicsContext.ClipOptions { nashiUnimplemented("GraphicsContext.ClipOptions.inverse") }
    }

    @frozen public struct GradientOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { nashiUnimplemented("GraphicsContext.GradientOptions.init(rawValue:)") }
        public static var `repeat`: GraphicsContext.GradientOptions { nashiUnimplemented("GraphicsContext.GradientOptions.repeat") }
        public static var mirror: GraphicsContext.GradientOptions { nashiUnimplemented("GraphicsContext.GradientOptions.mirror") }
        public static var linearColor: GraphicsContext.GradientOptions { nashiUnimplemented("GraphicsContext.GradientOptions.linearColor") }
    }

    @frozen public struct FilterOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { nashiUnimplemented("GraphicsContext.FilterOptions.init(rawValue:)") }
        public static var linearColor: GraphicsContext.FilterOptions { nashiUnimplemented("GraphicsContext.FilterOptions.linearColor") }
    }

    @frozen public struct BlurOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { nashiUnimplemented("GraphicsContext.BlurOptions.init(rawValue:)") }
        public static var opaque: GraphicsContext.BlurOptions { nashiUnimplemented("GraphicsContext.BlurOptions.opaque") }
        public static var dithersResult: GraphicsContext.BlurOptions { nashiUnimplemented("GraphicsContext.BlurOptions.dithersResult") }
    }

    @frozen public struct ShadowOptions: BitwiseCopyable, OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { nashiUnimplemented("GraphicsContext.ShadowOptions.init(rawValue:)") }
        public static var shadowAbove: GraphicsContext.ShadowOptions { nashiUnimplemented("GraphicsContext.ShadowOptions.shadowAbove") }
        public static var shadowOnly: GraphicsContext.ShadowOptions { nashiUnimplemented("GraphicsContext.ShadowOptions.shadowOnly") }
        public static var invertsAlpha: GraphicsContext.ShadowOptions { nashiUnimplemented("GraphicsContext.ShadowOptions.invertsAlpha") }
        public static var disablesGroup: GraphicsContext.ShadowOptions { nashiUnimplemented("GraphicsContext.ShadowOptions.disablesGroup") }
    }
}
