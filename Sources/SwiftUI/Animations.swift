// SPDX-License-Identifier: Apache-2.0

// Animations, transactions and what a probe needs to read their values: docs/spec/SwiftUI/Animations.md.

import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

@frozen public struct Animation: CustomDebugStringConvertible, CustomReflectable, CustomStringConvertible, Equatable, Hashable, Sendable {
    @usableFromInline internal indirect enum Curve: Hashable, Sendable {
        case standard
        case bezier(Double, Double, Double, Double, TimeInterval)
        /// A spring that keeps its velocity: response, damping fraction, blend duration.
        case spring(Double, Double, Double)
        /// Mass, stiffness, damping, initial velocity.
        case interpolating(Double, Double, Double, Double)
        case custom(AnyCustomAnimation)
        case delayed(Curve, TimeInterval)
        case speeded(Curve, Double)
        case repeated(Curve, count: Int?, autoreverses: Bool)
    }
    @usableFromInline internal let curve: Curve
    internal init(curve: Curve) { self.curve = curve }

    public static var `default`: Animation { Animation(curve: .standard) }
    public static var linear: Animation { linear(duration: 0.35) }
    public static func linear(duration: TimeInterval) -> Animation { timingCurve(0, 0, 1, 1, duration: duration) }
    public static var easeIn: Animation { easeIn(duration: 0.35) }
    public static func easeIn(duration: TimeInterval) -> Animation { timingCurve(0.42, 0, 1, 1, duration: duration) }
    public static var easeOut: Animation { easeOut(duration: 0.35) }
    public static func easeOut(duration: TimeInterval) -> Animation { timingCurve(0, 0, 0.58, 1, duration: duration) }
    public static var easeInOut: Animation { easeInOut(duration: 0.35) }
    public static func easeInOut(duration: TimeInterval) -> Animation { timingCurve(0.42, 0, 0.58, 1, duration: duration) }
    public static func timingCurve(_ p1x: Double, _ p1y: Double, _ p2x: Double, _ p2y: Double, duration: TimeInterval = 0.35) -> Animation {
        Animation(curve: .bezier(p1x, p1y, p2x, p2y, duration))
    }

    public static var spring: Animation { spring(duration: 0.5) }
    @_disfavoredOverload public static func spring(response: Double = 0.5, dampingFraction: Double = 0.825, blendDuration: TimeInterval = 0) -> Animation {
        Animation(curve: .spring(response, dampingFraction, blendDuration))
    }
    public static func spring(duration: TimeInterval = 0.5, bounce: Double = 0.0, blendDuration: Double = 0) -> Animation {
        Animation(curve: .spring(duration, dampingFraction(bounce: bounce), blendDuration))
    }
    public static var interactiveSpring: Animation { interactiveSpring(duration: 0.15) }
    @_disfavoredOverload public static func interactiveSpring(response: Double = 0.15, dampingFraction: Double = 0.86, blendDuration: TimeInterval = 0.25) -> Animation {
        Animation(curve: .spring(response, dampingFraction, blendDuration))
    }
    public static func interactiveSpring(duration: TimeInterval = 0.15, extraBounce: Double = 0.0, blendDuration: TimeInterval = 0.25) -> Animation {
        spring(duration: duration, bounce: 0.15 + extraBounce, blendDuration: blendDuration)
    }
    public static var interpolatingSpring: Animation { interpolatingSpring(duration: 0.5) }
    public static func interpolatingSpring(duration: TimeInterval = 0.5, bounce: Double = 0.0, initialVelocity: Double = 0.0) -> Animation {
        let natural = 2 * Double.pi / duration
        return interpolatingSpring(stiffness: natural * natural, damping: 2 * dampingFraction(bounce: bounce) * natural, initialVelocity: initialVelocity)
    }
    public static func interpolatingSpring(mass: Double = 1.0, stiffness: Double, damping: Double, initialVelocity: Double = 0.0) -> Animation {
        Animation(curve: .interpolating(mass, stiffness, damping, initialVelocity))
    }
    public static var bouncy: Animation { bouncy() }
    public static func bouncy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { spring(duration: duration, bounce: 0.3 + extraBounce) }
    public static var smooth: Animation { smooth() }
    public static func smooth(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { spring(duration: duration, bounce: extraBounce) }
    public static var snappy: Animation { snappy() }
    public static func snappy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { spring(duration: duration, bounce: 0.15 + extraBounce) }
    private static func dampingFraction(bounce: Double) -> Double { bounce >= 0 ? 1 - bounce : 1 / (1 + bounce) }

    public func delay(_ delay: TimeInterval) -> Animation { Animation(curve: .delayed(curve, delay)) }
    public func speed(_ speed: Double) -> Animation { Animation(curve: .speeded(curve, speed)) }
    public func repeatCount(_ repeatCount: Int, autoreverses: Bool = true) -> Animation { Animation(curve: .repeated(curve, count: repeatCount, autoreverses: autoreverses)) }
    public func repeatForever(autoreverses: Bool = true) -> Animation { Animation(curve: .repeated(curve, count: nil, autoreverses: autoreverses)) }
    public init<A>(_ base: A) where A : CustomAnimation { curve = .custom(AnyCustomAnimation(base: base)) }
    public func animate<V>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? where V : VectorArithmetic {
        guard !time.isNaN else { nashiUnimplemented("Animation.animate(value:time:context:) at a time that is no number") }
        return curve.value(of: value, time: time, context: &context, depth: 0)
    }
    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.curve == rhs.curve }
    public nonisolated func hash(into hasher: inout Hasher) { hasher.combine(curve) }
    public nonisolated var description: String { nashiUnimplemented("Animation.description") }
    public nonisolated var debugDescription: String { nashiUnimplemented("Animation.debugDescription") }
    public nonisolated var customMirror: Mirror { nashiUnimplemented("Animation.customMirror") }

    /// Whether this animation, started while `previous` runs on the same value, takes its place.
    internal func merges<V: VectorArithmetic>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool {
        if case .custom(let custom) = curve {
            return custom.base.shouldMerge(previous: previous, value: value, time: time, context: &context)
        }
        guard curve.isPersistentSpring, previous.curve.isPersistentSpring else { return false }
        // The successor goes on from where the spring is and as fast as it moves.
        if var spring = context.state.slots[0] as? SpringState<V> {
            (spring.time, spring.asked) = (0, 0)
            context.state.slots[0] = spring
        }
        return true
    }
}

@usableFromInline internal struct AnyCustomAnimation: Hashable, Sendable {
    let base: any CustomAnimation
    @usableFromInline static func == (lhs: AnyCustomAnimation, rhs: AnyCustomAnimation) -> Bool { AnyHashable(lhs.base) == AnyHashable(rhs.base) }
    @usableFromInline func hash(into hasher: inout Hasher) { hasher.combine(AnyHashable(base)) }
}

private struct SpringState<V: VectorArithmetic> {
    var time: TimeInterval = 0
    /// The time of the last call, which the integration may stop just short of.
    var asked: TimeInterval = 0
    var position: V = .zero
    var velocity: V = .zero
}

private struct RepeatState {
    var cycle = 0
    var start: TimeInterval = 0
}

// The step of a persistent spring, what one call integrates after too long a gap, and when it is
// at rest, all found from the recorded values: docs/spec/SwiftUI/Animations.md, "Springs on the target".
private let springStep = 1.0 / 300
private let springLongestGap = 1.0
private let springGapStep = 1.0 / 60
private let restSquared = 0.06 * 0.06
private let restShare = 0.01
private let restDistanceSquared = 1e-6 * 1e-6

private extension Animation.Curve {
    var isPersistentSpring: Bool {
        switch self {
        case .standard, .spring: return true
        default: return false
        }
    }

    func value<V: VectorArithmetic>(of value: V, time: TimeInterval, context: inout AnimationContext<V>, depth: Int) -> V? {
        switch self {
        case .standard:
            return Self.springValue(value, response: 0.5, fraction: 1, time: time, context: &context, depth: depth)
        case .spring(let response, let fraction, _):
            return Self.springValue(value, response: response, fraction: fraction, time: time, context: &context, depth: depth)
        case .bezier(let x1, let y1, let x2, let y2, let duration):
            guard (0...1).contains(x1), (0...1).contains(x2), y1.isFinite, y2.isFinite else {
                nashiUnimplemented("Animation.timingCurve(_:_:_:_:duration:) with these control points")
            }
            guard let progress = Self.progress(time, duration: duration) else { return nil }
            return value.scaled(Self.bezier(progress, x1, y1, x2, y2))
        case .interpolating(let mass, let stiffness, let damping, let velocity):
            guard mass > 0, mass.isFinite, stiffness > 0, stiffness.isFinite, damping >= 0, damping.isFinite, velocity.isFinite else {
                nashiUnimplemented("Animation.interpolatingSpring with these parameters")
            }
            let spring = CASpringAnimation()
            spring.mass = CGFloat(mass)
            spring.stiffness = CGFloat(stiffness)
            spring.damping = CGFloat(damping)
            spring.initialVelocity = CGFloat(velocity)
            if time >= spring.settlingDuration { return nil }
            return value.scaled(Self.interpolated(max(0, time), mass: mass, stiffness: stiffness, damping: damping, velocity: velocity))
        case .custom(let custom):
            return custom.base.animate(value: value, time: time, context: &context)
        case .delayed(let base, let delay):
            guard delay.isFinite, delay >= 0 else { nashiUnimplemented("Animation.delay(_:) with a negative or unbounded delay") }
            return base.value(of: value, time: max(0, time - delay), context: &context, depth: depth + 1)
        case .speeded(let base, let speed):
            guard speed.isFinite, speed > 0 else { nashiUnimplemented("Animation.speed(_:) with a speed that is not positive and finite") }
            return base.value(of: value, time: time * speed, context: &context, depth: depth + 1)
        case .repeated(let base, let count, let autoreverses):
            if let count, count < 1 { nashiUnimplemented("Animation.repeatCount(_:autoreverses:) with a count below 1") }
            var state = context.state.slots[depth] as? RepeatState ?? RepeatState()
            let backwards = autoreverses && !state.cycle.isMultiple(of: 2)
            guard let inner = base.value(of: value, time: time - state.start, context: &context, depth: depth + 1) else {
                if let count, state.cycle >= count - 1 { return nil }
                // The next play starts at the time at which this one is seen to have ended.
                state.cycle += 1
                state.start = time
                context.state.slots = context.state.slots.filter { $0.key < depth }
                context.state.slots[depth] = state
                return backwards ? .zero : value
            }
            guard backwards else { return inner }
            return value - inner
        }
    }

    static func progress(_ time: TimeInterval, duration: TimeInterval) -> Double? {
        guard duration >= 0 else { nashiUnimplemented("Animation with a negative duration") }
        if duration == 0 || time > duration { return nil }
        return time <= 0 ? 0 : time / duration
    }

    static func bezier(_ x: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Double {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        func point(_ s: Double, _ a: Double, _ b: Double) -> Double {
            let r = 1 - s
            return 3 * r * r * s * a + 3 * r * s * s * b + s * s * s
        }
        var low = 0.0, high = 1.0
        for _ in 0..<60 {
            let middle = (low + high) / 2
            if point(middle, x1, x2) < x { low = middle } else { high = middle }
        }
        return point((low + high) / 2, y1, y2)
    }

    /// The closed form of a spring from 0 to 1. Above critical damping it is the critical one.
    static func interpolated(_ time: Double, mass: Double, stiffness: Double, damping: Double, velocity: Double) -> Double {
        let natural = (stiffness / mass).squareRoot()
        let ratio = min(1, damping / (2 * (stiffness * mass).squareRoot()))
        if ratio == 1 { return 1 + exp(-natural * time) * (-1 + (velocity - natural) * time) }
        let damped = natural * (1 - ratio * ratio).squareRoot()
        let sine = (velocity - ratio * natural) / damped
        return 1 + exp(-ratio * natural * time) * (-cos(damped * time) + sine * sin(damped * time))
    }

    static func springValue<V: VectorArithmetic>(_ value: V, response: Double, fraction: Double, time: TimeInterval,
                                                 context: inout AnimationContext<V>, depth: Int) -> V? {
        guard response > 0, response.isFinite, fraction >= 0, fraction.isFinite else {
            nashiUnimplemented("Animation.spring with these parameters")
        }
        let natural = 2 * Double.pi / response
        let stiffness = natural * natural, damping = 2 * fraction * natural
        var state = context.state.slots[depth] as? SpringState<V> ?? SpringState<V>()
        if time < state.time { state = SpringState() }
        func acceleration() -> V { (value - state.position).scaled(stiffness) - state.velocity.scaled(damping) }
        // A call too long after the one before it moves the spring by one frame only.
        let skipped = time - state.asked > springLongestGap
        let end = skipped ? state.time + springGapStep : time
        while state.time + springStep < end {
            state.time += springStep
            state.velocity += acceleration().scaled(springStep)
            state.position += state.velocity.scaled(springStep)
        }
        if skipped { state.time = time }
        state.asked = time
        context.state.slots[depth] = state
        // A spring whose value is zero, as after a change there and back, rests by its distance alone.
        let near = max(restShare * restShare * value.magnitudeSquared, restDistanceSquared)
        if state.velocity.magnitudeSquared <= restSquared && acceleration().magnitudeSquared <= restSquared
            && (value - state.position).magnitudeSquared <= near { return nil }
        return state.position
    }
}

internal extension VectorArithmetic {
    func scaled(_ factor: Double) -> Self {
        var result = self
        result.scale(by: factor)
        return result
    }
}

@frozen public struct Transaction {
    @usableFromInline internal var storedAnimation: Animation?
    @usableFromInline internal var storedDisables = false
    public init() {}
    public init(animation: Animation?) { storedAnimation = animation }
    public var animation: Animation? {
        get { storedAnimation }
        set { storedAnimation = newValue }
    }
    public var disablesAnimations: Bool {
        get { storedDisables }
        set { storedDisables = newValue }
    }
}

public func withAnimation<Result>(_ animation: Animation? = .default, _ body: () throws -> Result) rethrows -> Result {
    var transaction = CurrentTransaction.value
    transaction.animation = animation
    return try withTransaction(transaction, body)
}

public func withTransaction<Result>(_ transaction: Transaction, _ body: () throws -> Result) rethrows -> Result {
    // A change made off the main thread is delivered later, in no transaction.
    guard Thread.isMainThread else { return try body() }
    let previous = CurrentTransaction.value
    // What changed in another transaction is drawn under its own, apart from what changes in the closure.
    CurrentTransaction.flush(before: transaction)
    CurrentTransaction.value = transaction
    defer {
        // The rest of an outer closure goes on in its transaction, so what changed in this one is drawn now.
        if !CurrentTransaction.same(previous, Transaction()) { CurrentTransaction.flush(before: previous) }
        CurrentTransaction.value = previous
    }
    return try body()
}

public func withTransaction<R, V>(_ keyPath: WritableKeyPath<Transaction, V>, _ value: V, _ body: () throws -> R) rethrows -> R {
    var transaction = Thread.isMainThread ? CurrentTransaction.value : Transaction()
    transaction[keyPath: keyPath] = value
    return try withTransaction(transaction, body)
}

public protocol VectorArithmetic: AdditiveArithmetic {
    var magnitudeSquared: Double { get }
    mutating func scale(by rhs: Double)
}

extension Double: VectorArithmetic {
    public var magnitudeSquared: Double { self * self }
    public mutating func scale(by rhs: Double) { self *= rhs }
}

public struct AnimationState<Value> where Value : VectorArithmetic {
    /// What the built-in animations keep, by their depth in the animation they are part of.
    internal var slots: [Int: Any] = [:]
    public init() {}
}

public struct AnimationContext<Value> where Value : VectorArithmetic {
    internal var state: AnimationState<Value>
    public func withState<T>(_ state: AnimationState<T>) -> AnimationContext<T> where T : VectorArithmetic { AnimationContext<T>(state: state) }
}

@preconcurrency public protocol CustomAnimation: Hashable, Sendable {
    nonisolated func animate<V>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? where V : VectorArithmetic
    nonisolated func velocity<V>(value: V, time: TimeInterval, context: AnimationContext<V>) -> V? where V : VectorArithmetic
    nonisolated func shouldMerge<V>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool where V : VectorArithmetic
}

public extension CustomAnimation {
    nonisolated func velocity<V>(value: V, time: TimeInterval, context: AnimationContext<V>) -> V? where V : VectorArithmetic { nil }
    nonisolated func shouldMerge<V>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool where V : VectorArithmetic { false }
}

@frozen public struct UnitPoint: BitwiseCopyable, Hashable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public init() { (x, y) = (0, 0) }
    public init(x: CGFloat, y: CGFloat) { (self.x, self.y) = (x, y) }
    public static var zero: UnitPoint { UnitPoint() }
    public static var center: UnitPoint { UnitPoint(x: 0.5, y: 0.5) }
    public static var leading: UnitPoint { UnitPoint(x: 0, y: 0.5) }
    public static var trailing: UnitPoint { UnitPoint(x: 1, y: 0.5) }
    public static var top: UnitPoint { UnitPoint(x: 0.5, y: 0) }
    public static var bottom: UnitPoint { UnitPoint(x: 0.5, y: 1) }
    public static var topLeading: UnitPoint { UnitPoint(x: 0, y: 0) }
    public static var topTrailing: UnitPoint { UnitPoint(x: 1, y: 0) }
    public static var bottomLeading: UnitPoint { UnitPoint(x: 0, y: 1) }
    public static var bottomTrailing: UnitPoint { UnitPoint(x: 1, y: 1) }
}

public extension View {
    nonisolated func animation<V>(_ animation: Animation?, value: V) -> some View where V : Equatable {
        ValueAnimationView(content: self, animation: animation, value: value)
    }
    nonisolated func scaleEffect(_ s: CGFloat, anchor: UnitPoint = .center) -> some View {
        ScaleEffectView(content: self, x: s, y: s, anchor: anchor)
    }
    nonisolated func scaleEffect(x: CGFloat = 1.0, y: CGFloat = 1.0, anchor: UnitPoint = .center) -> some View {
        ScaleEffectView(content: self, x: x, y: y, anchor: anchor)
    }
}
