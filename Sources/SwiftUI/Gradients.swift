// SPDX-License-Identifier: Apache-2.0

// Gradients as shape styles and views, from docs/spec/SwiftUI/Gradients.md.
import Foundation
internal import NashiRuntime

@frozen public nonisolated struct UnitPoint: BitwiseCopyable, Equatable, Hashable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public init() { nashiUnimplemented("UnitPoint.init()") }
    public init(x: CGFloat, y: CGFloat) { nashiUnimplemented("UnitPoint.init(x:y:)") }
    public static let zero: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.zero") }()
    public static let topLeading: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.topLeading") }()
    public static let top: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.top") }()
    public static let topTrailing: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.topTrailing") }()
    public static let leading: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.leading") }()
    public static let center: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.center") }()
    public static let trailing: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.trailing") }()
    public static let bottomLeading: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.bottomLeading") }()
    public static let bottom: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.bottom") }()
    public static let bottomTrailing: UnitPoint = { () -> UnitPoint in nashiUnimplemented("UnitPoint.bottomTrailing") }()
    public static func == (lhs: UnitPoint, rhs: UnitPoint) -> Bool { nashiUnimplemented("UnitPoint.==(_:_:)") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("UnitPoint.hash(into:)") }
}

@frozen public nonisolated struct Gradient: Equatable, Hashable, Sendable {
    @frozen public nonisolated struct Stop: Equatable, Hashable, Sendable {
        public var color: Color
        public var location: CGFloat
        public init(color: Color, location: CGFloat) { nashiUnimplemented("Gradient.Stop.init(color:location:)") }
        public static func == (lhs: Stop, rhs: Stop) -> Bool { nashiUnimplemented("Gradient.Stop.==(_:_:)") }
        public func hash(into hasher: inout Hasher) { nashiUnimplemented("Gradient.Stop.hash(into:)") }
    }

    public var stops: [Gradient.Stop]
    public init(colors: [Color]) { nashiUnimplemented("Gradient.init(colors:)") }
    public init(stops: [Gradient.Stop]) { nashiUnimplemented("Gradient.init(stops:)") }
    public static func == (lhs: Gradient, rhs: Gradient) -> Bool { nashiUnimplemented("Gradient.==(_:_:)") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("Gradient.hash(into:)") }
}

@frozen public nonisolated struct LinearGradient: ShapeStyle {
    public nonisolated init(gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) { nashiUnimplemented("LinearGradient.init(gradient:startPoint:endPoint:)") }
    public nonisolated init(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) { nashiUnimplemented("LinearGradient.init(colors:startPoint:endPoint:)") }
    public nonisolated init(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) { nashiUnimplemented("LinearGradient.init(stops:startPoint:endPoint:)") }
}

extension LinearGradient: View { public var body: Never { nashiUnimplemented("LinearGradient.body") } }

extension ShapeStyle where Self == LinearGradient {
    public nonisolated static func linearGradient(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient { nashiUnimplemented("ShapeStyle.linearGradient(colors:startPoint:endPoint:)") }
    public nonisolated static func linearGradient(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient { nashiUnimplemented("ShapeStyle.linearGradient(stops:startPoint:endPoint:)") }
}

@frozen public nonisolated struct RadialGradient: ShapeStyle {
    public nonisolated init(gradient: Gradient, center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) { nashiUnimplemented("RadialGradient.init(gradient:center:startRadius:endRadius:)") }
    public nonisolated init(colors: [Color], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) { nashiUnimplemented("RadialGradient.init(colors:center:startRadius:endRadius:)") }
    public nonisolated init(stops: [Gradient.Stop], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) { nashiUnimplemented("RadialGradient.init(stops:center:startRadius:endRadius:)") }
}

extension RadialGradient: View { public var body: Never { nashiUnimplemented("RadialGradient.body") } }

extension ShapeStyle where Self == RadialGradient {
    public nonisolated static func radialGradient(colors: [Color], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient { nashiUnimplemented("ShapeStyle.radialGradient(colors:center:startRadius:endRadius:)") }
    public nonisolated static func radialGradient(stops: [Gradient.Stop], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient { nashiUnimplemented("ShapeStyle.radialGradient(stops:center:startRadius:endRadius:)") }
}

@frozen public nonisolated struct AnyShapeStyle: ShapeStyle {
    public init<S>(_ style: S) where S : ShapeStyle { nashiUnimplemented("AnyShapeStyle.init(_:)") }
}
