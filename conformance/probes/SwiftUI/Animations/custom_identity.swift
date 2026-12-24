// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

/// Answers the time it is given, until one second.
private struct Echo: CustomAnimation {
    let id: Int
    static func == (lhs: Echo, rhs: Echo) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        if time > 1 { return nil }
        var part = value
        part.scale(by: time)
        return part
    }
}

func probe_SwiftUI_Animations_custom_identity(_ r: Recorder) {
    let first = Animation(Echo(id: 1))
    r.record("sameId", first == Animation(Echo(id: 1)))
    r.record("sameHash", first.hashValue == Animation(Echo(id: 1)).hashValue)
    r.record("otherId", first == Animation(Echo(id: 2)))
    r.record("againstLinear", first == Animation.linear)
    r.record("delayed", first.delay(1) == first)
}
