// SPDX-License-Identifier: Apache-2.0

// How long a spring takes to come to rest: docs/spec/QuartzCore/AnimationObjects.md, "Settling".
import Foundation
internal import NashiRuntime

private let restDistance = 0.001
private let forever = Double(Float.greatestFiniteMagnitude)
// Ten thousand seconds of tenths: no recorded spring that needs a search rests later.
private let stepLimit = 100_000

private func untraced() -> Never { nashiUnimplemented("CASpringAnimation.settlingDuration") }

/// The seconds, at speed 1, until a spring released one unit from rest stays within a thousandth.
func nashiSettlingDuration(mass: Double, stiffness: Double, damping: Double,
                           initialVelocity: Double, allowsOverdamping: Bool) -> Double {
    if damping == .infinity { return 0 }
    guard mass.isFinite, stiffness.isFinite, initialVelocity.isFinite else { untraced() }
    let decay = damping / (2 * mass)
    if decay == 0 { return forever }
    let natural = (stiffness / mass).squareRoot()
    let ratio = damping / (2 * (stiffness * mass).squareRoot())
    if ratio < 1 {
        // The time at which the envelope of the oscillation reaches the rest distance.
        let damped = (natural * natural - decay * decay).squareRoot()
        let envelope = 1 + abs((decay - initialVelocity) / damped)
        return min(log(envelope / restDistance) / decay, forever)
    }
    if !allowsOverdamping || ratio == 1 {
        let slope = natural - initialVelocity
        return firstTenth(turningAt: -initialVelocity / (natural * slope)) { t in (1 + slope * t) * exp(-natural * t) }
    }
    // How a starting velocity enters an overdamped spring is not recorded.
    guard initialVelocity == 0 else { untraced() }
    let root = (decay * decay - natural * natural).squareRoot()
    let fast = decay + root
    let slow = natural * natural / fast
    return firstTenth(turningAt: log(fast / slow) / root) { t in
        (fast * exp(-fast * t) - slow * exp(-slow * t)) / (2 * root)
    }
}

// The first tenth of a second from which the spring stays at rest: passing through the end
// on the way to its last turn does not count.
private func firstTenth(turningAt turn: Double, _ distance: (Double) -> Double) -> Double {
    let lastSwing = turn > 0 && abs(distance(turn)) >= restDistance ? turn : 0
    for step in 1...stepLimit {
        let time = Double(step) / 10
        if time > lastSwing && abs(distance(time)) < restDistance { return time }
    }
    untraced()
}
