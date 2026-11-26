// SPDX-License-Identifier: Apache-2.0
// assign(to:on:) on Just writes the value to the property before it returns.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_just(_ r: Recorder) {
    final class Target {
        var number = 0 { didSet { sets += 1 } }
        var label = "" { didSet { sets += 1 } }
        var maybe: Int? = nil
        var sets = 0
    }
    let target = Target()
    let cancellable = Just<Int>(4).assign(to: \Target.number, on: target)
    r.record("value", target.number)
    r.record("sets", target.sets)
    withExtendedLifetime(cancellable) {}
}
