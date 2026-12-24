// SPDX-License-Identifier: Apache-2.0

// Animations, transactions and what a probe needs to read their values: docs/spec/SwiftUI/Animations.md.

import Foundation
import CoreGraphics
internal import NashiRuntime

@frozen public struct Animation: CustomDebugStringConvertible, CustomReflectable, CustomStringConvertible, Equatable, Hashable, Sendable {
    @usableFromInline internal indirect enum Curve: Hashable, Sendable {
        case standard, linear(TimeInterval), easeInOut(TimeInterval), delayed(Curve, TimeInterval)
    }
    @usableFromInline internal let curve: Curve
    internal init(curve: Curve) { self.curve = curve }
    public static var `default`: Animation { Animation(curve: .standard) }
    public static var linear: Animation { linear(duration: 0.35) }
    public static func linear(duration: TimeInterval) -> Animation { Animation(curve: .linear(duration)) }
    public static func easeInOut(duration: TimeInterval) -> Animation { Animation(curve: .easeInOut(duration)) }
    public static var easeIn: Animation { nashiUnimplemented("Animation.easeIn") }
    public static func easeIn(duration: TimeInterval) -> Animation { nashiUnimplemented("Animation.easeIn(duration:)") }
    public static var easeOut: Animation { nashiUnimplemented("Animation.easeOut") }
    public static func easeOut(duration: TimeInterval) -> Animation { nashiUnimplemented("Animation.easeOut(duration:)") }
    public static var easeInOut: Animation { nashiUnimplemented("Animation.easeInOut") }
    public static func timingCurve(_ p1x: Double, _ p1y: Double, _ p2x: Double, _ p2y: Double, duration: TimeInterval = 0.35) -> Animation { nashiUnimplemented("Animation.timingCurve(_:_:_:_:duration:)") }
    public static var spring: Animation { nashiUnimplemented("Animation.spring") }
    public static func spring(response: Double = 0.5, dampingFraction: Double = 0.825, blendDuration: TimeInterval = 0) -> Animation { nashiUnimplemented("Animation.spring(response:dampingFraction:blendDuration:)") }
    @_disfavoredOverload public static func spring(duration: TimeInterval = 0.5, bounce: Double = 0.0, blendDuration: Double = 0) -> Animation { nashiUnimplemented("Animation.spring(duration:bounce:blendDuration:)") }
    public static var interactiveSpring: Animation { nashiUnimplemented("Animation.interactiveSpring") }
    public static func interactiveSpring(response: Double = 0.15, dampingFraction: Double = 0.86, blendDuration: TimeInterval = 0.25) -> Animation { nashiUnimplemented("Animation.interactiveSpring(response:dampingFraction:blendDuration:)") }
    @_disfavoredOverload public static func interactiveSpring(duration: TimeInterval = 0.15, extraBounce: Double = 0.0, blendDuration: TimeInterval = 0.25) -> Animation { nashiUnimplemented("Animation.interactiveSpring(duration:extraBounce:blendDuration:)") }
    public static var interpolatingSpring: Animation { nashiUnimplemented("Animation.interpolatingSpring") }
    public static func interpolatingSpring(duration: TimeInterval = 0.5, bounce: Double = 0.0, initialVelocity: Double = 0.0) -> Animation { nashiUnimplemented("Animation.interpolatingSpring(duration:bounce:initialVelocity:)") }
    public static func interpolatingSpring(mass: Double = 1.0, stiffness: Double, damping: Double, initialVelocity: Double = 0.0) -> Animation { nashiUnimplemented("Animation.interpolatingSpring(mass:stiffness:damping:initialVelocity:)") }
    public static var bouncy: Animation { nashiUnimplemented("Animation.bouncy") }
    public static func bouncy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { nashiUnimplemented("Animation.bouncy(duration:extraBounce:)") }
    public static var smooth: Animation { nashiUnimplemented("Animation.smooth") }
    public static func smooth(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { nashiUnimplemented("Animation.smooth(duration:extraBounce:)") }
    public static var snappy: Animation { nashiUnimplemented("Animation.snappy") }
    public static func snappy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { nashiUnimplemented("Animation.snappy(duration:extraBounce:)") }
    public func delay(_ delay: TimeInterval) -> Animation { Animation(curve: .delayed(curve, delay)) }
    public func speed(_ speed: Double) -> Animation { nashiUnimplemented("Animation.speed(_:)") }
    public func repeatCount(_ repeatCount: Int, autoreverses: Bool = true) -> Animation { nashiUnimplemented("Animation.repeatCount(_:autoreverses:)") }
    public func repeatForever(autoreverses: Bool = true) -> Animation { nashiUnimplemented("Animation.repeatForever(autoreverses:)") }
    public init<A>(_ base: A) where A : CustomAnimation { nashiUnimplemented("Animation.init(_:)") }
    public func animate<V>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? where V : VectorArithmetic { nashiUnimplemented("Animation.animate(value:time:context:)") }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.curve == rhs.curve }
    public nonisolated func hash(into hasher: inout Hasher) { hasher.combine(curve) }
    public nonisolated var description: String { nashiUnimplemented("Animation.description") }
    public nonisolated var debugDescription: String { nashiUnimplemented("Animation.debugDescription") }
    public nonisolated var customMirror: Mirror { nashiUnimplemented("Animation.customMirror") }
}

@frozen public struct Transaction {
    public init() { nashiUnimplemented("Transaction.init()") }
    public init(animation: Animation?) { nashiUnimplemented("Transaction.init(animation:)") }
    public var animation: Animation? {
        get { nashiUnimplemented("Transaction.animation") }
        set { nashiUnimplemented("Transaction.animation") }
    }
    public var disablesAnimations: Bool {
        get { nashiUnimplemented("Transaction.disablesAnimations") }
        set { nashiUnimplemented("Transaction.disablesAnimations") }
    }
}

public func withAnimation<Result>(_ animation: Animation? = .default, _ body: () throws -> Result) rethrows -> Result { try body() }

public func withTransaction<Result>(_ transaction: Transaction, _ body: () throws -> Result) rethrows -> Result { nashiUnimplemented("withTransaction(_:_:)") }

public func withTransaction<R, V>(_ keyPath: WritableKeyPath<Transaction, V>, _ value: V, _ body: () throws -> R) rethrows -> R { nashiUnimplemented("withTransaction(_:_:_:)") }

public protocol VectorArithmetic: AdditiveArithmetic {
    var magnitudeSquared: Double { get }
    mutating func scale(by rhs: Double)
}

extension Double: VectorArithmetic {
    public var magnitudeSquared: Double { nashiUnimplemented("Double.magnitudeSquared") }
    public mutating func scale(by rhs: Double) { nashiUnimplemented("Double.scale(by:)") }
}

public struct AnimationState<Value> where Value : VectorArithmetic {
    public init() { nashiUnimplemented("AnimationState.init()") }
}

public struct AnimationContext<Value> where Value : VectorArithmetic {
    public func withState<T>(_ state: AnimationState<T>) -> AnimationContext<T> where T : VectorArithmetic { nashiUnimplemented("AnimationContext.withState(_:)") }
}

@preconcurrency public protocol CustomAnimation: Hashable, Sendable {
    nonisolated func animate<V>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? where V : VectorArithmetic
    nonisolated func velocity<V>(value: V, time: TimeInterval, context: AnimationContext<V>) -> V? where V : VectorArithmetic
    nonisolated func shouldMerge<V>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool where V : VectorArithmetic
}

public extension CustomAnimation {
    nonisolated func velocity<V>(value: V, time: TimeInterval, context: AnimationContext<V>) -> V? where V : VectorArithmetic { nashiUnimplemented("CustomAnimation.velocity(value:time:context:)") }
    nonisolated func shouldMerge<V>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool where V : VectorArithmetic { nashiUnimplemented("CustomAnimation.shouldMerge(previous:value:time:context:)") }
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

public extension View {
    nonisolated func animation<V>(_ animation: Animation?, value: V) -> some View where V : Equatable { nashiUnimplemented("View.animation(_:value:)") }
    nonisolated func scaleEffect(_ s: CGFloat, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(_:anchor:)") }
    nonisolated func scaleEffect(x: CGFloat = 1.0, y: CGFloat = 1.0, anchor: UnitPoint = .center) -> some View { nashiUnimplemented("View.scaleEffect(x:y:anchor:)") }
}
