// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

@frozen public struct Angle: BitwiseCopyable, Comparable, Hashable, Sendable {
    public var radians: Double
    public var degrees: Double {
        get { nashiUnimplemented("Angle.degrees") }
        set { nashiUnimplemented("Angle.degrees") }
    }
    public init() { nashiUnimplemented("Angle.init()") }
    public init(radians: Double) { nashiUnimplemented("Angle.init(radians:)") }
    public init(degrees: Double) { nashiUnimplemented("Angle.init(degrees:)") }
    public static var zero: Angle { nashiUnimplemented("Angle.zero") }
    public static func degrees(_ degrees: Double) -> Angle { nashiUnimplemented("Angle.degrees(_:)") }
    public static func radians(_ radians: Double) -> Angle { nashiUnimplemented("Angle.radians(_:)") }
    public static func < (lhs: Angle, rhs: Angle) -> Bool { nashiUnimplemented("Angle.<") }
}

@frozen public struct UnitPoint: BitwiseCopyable, Hashable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public init() { nashiUnimplemented("UnitPoint.init()") }
    public init(x: CGFloat, y: CGFloat) { nashiUnimplemented("UnitPoint.init(x:y:)") }
    public static var zero: UnitPoint { nashiUnimplemented("UnitPoint.zero") }
    public static var center: UnitPoint { nashiUnimplemented("UnitPoint.center") }
    public static var leading: UnitPoint { nashiUnimplemented("UnitPoint.leading") }
    public static var trailing: UnitPoint { nashiUnimplemented("UnitPoint.trailing") }
    public static var top: UnitPoint { nashiUnimplemented("UnitPoint.top") }
    public static var bottom: UnitPoint { nashiUnimplemented("UnitPoint.bottom") }
    public static var topLeading: UnitPoint { nashiUnimplemented("UnitPoint.topLeading") }
    public static var topTrailing: UnitPoint { nashiUnimplemented("UnitPoint.topTrailing") }
    public static var bottomLeading: UnitPoint { nashiUnimplemented("UnitPoint.bottomLeading") }
    public static var bottomTrailing: UnitPoint { nashiUnimplemented("UnitPoint.bottomTrailing") }
}

public struct ContentShapeKinds: OptionSet, Sendable {
    public var rawValue: Int
    public init(rawValue: Int) { nashiUnimplemented("ContentShapeKinds.init(rawValue:)") }
    public static var interaction: ContentShapeKinds { nashiUnimplemented("ContentShapeKinds.interaction") }
    public static var dragPreview: ContentShapeKinds { nashiUnimplemented("ContentShapeKinds.dragPreview") }
    public static var contextMenuPreview: ContentShapeKinds { nashiUnimplemented("ContentShapeKinds.contextMenuPreview") }
    public static var hoverEffect: ContentShapeKinds { nashiUnimplemented("ContentShapeKinds.hoverEffect") }
    public static var accessibility: ContentShapeKinds { nashiUnimplemented("ContentShapeKinds.accessibility") }
}

public extension Color {
    enum RGBColorSpace: Hashable, Sendable {
        case sRGB
        case sRGBLinear
        case displayP3
    }
    init(_ colorSpace: RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) {
        nashiUnimplemented("Color.init(_:white:opacity:)")
    }
}

public extension View {
    nonisolated func clipped(antialiased: Bool = false) -> some View { nashiUnimplemented("View.clipped(antialiased:)") }
    nonisolated func clipShape<S>(_ shape: S, style: FillStyle = FillStyle()) -> some View where S : Shape { nashiUnimplemented("View.clipShape(_:style:)") }
    nonisolated func shadow(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some View { nashiUnimplemented("View.shadow(color:radius:x:y:)") }
    nonisolated func scaleEffect(_ s: CGFloat, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(_:anchor:)") }
    nonisolated func scaleEffect(_ scale: CGSize, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(_:anchor:)") }
    nonisolated func scaleEffect(x: CGFloat = 1.0, y: CGFloat = 1.0, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(x:y:anchor:)") }
    nonisolated func rotationEffect(_ angle: Angle, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.rotationEffect(_:anchor:)") }
    nonisolated func brightness(_ amount: Double) -> some View { nashiUnimplemented("View.brightness(_:)") }
    nonisolated func saturation(_ amount: Double) -> some View { nashiUnimplemented("View.saturation(_:)") }
    nonisolated func position(_ position: CGPoint) -> some View { nashiUnimplemented("View.position(_:)") }
    nonisolated func position(x: CGFloat = 0, y: CGFloat = 0) -> some View { nashiUnimplemented("View.position(x:y:)") }
    nonisolated func zIndex(_ value: Double) -> some View { nashiUnimplemented("View.zIndex(_:)") }
    nonisolated func allowsHitTesting(_ enabled: Bool) -> some View { nashiUnimplemented("View.allowsHitTesting(_:)") }
    nonisolated func contentShape<S>(_ kind: ContentShapeKinds, _ shape: S, eoFill: Bool = false) -> some View where S : Shape { nashiUnimplemented("View.contentShape(_:_:eoFill:)") }
}
