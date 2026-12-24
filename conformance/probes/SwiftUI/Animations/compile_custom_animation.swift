// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private struct Still: CustomAnimation {
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? { nil }
}

private func hashed<T: Hashable>(_ value: T) {}
private func sent<T: Sendable>(_ value: T) {}

/// Compiles only while every custom animation is hashable and sendable by the protocol alone.
private func inherited<A: CustomAnimation>(_ animation: A) {
    hashed(animation)
    sent(animation)
}

private func total<V: VectorArithmetic>(_ a: V, _ b: V) -> V {
    var sum: V = .zero
    sum = a + b - .zero
    return sum == a ? a : sum
}

@MainActor
func probe_SwiftUI_Animations_compile_custom_animation(_ r: Recorder) {
    let use = { (context: inout AnimationContext<Double>) in
        inherited(Still())
        let animation = Animation(Still())
        let other: AnimationContext<Double> = context.withState(AnimationState<Double>())
        _ = other
        var amount = 1.0
        amount.scale(by: 2)
        _ = (amount.magnitudeSquared, total(1.0, 2.0))
        _ = Still().velocity(value: 1.0, time: 0, context: context)
        _ = Still().shouldMerge(previous: animation, value: 1.0, time: 0, context: &context)
        return animation.animate(value: 1.0, time: 0, context: &context)
    }
    _ = use
    r.record("compiles", true)
}
