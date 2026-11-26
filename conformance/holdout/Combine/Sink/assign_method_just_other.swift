// SPDX-License-Identifier: Apache-2.0
// assign(to:on:) on Just writes the value to the property before it returns.
// The public set observes the same behavior with other inputs in assign_method_just.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_just_other(_ r: Recorder) {
    final class Target {
        var number = 0 { didSet { sets += 1 } }
        var label = "" { didSet { sets += 1 } }
        var maybe: Int? = nil
        var sets = 0
    }
    let target = Target()
    let cancellable = Just<String>("p").assign(to: \Target.label, on: target)
    r.record("value", target.label)
    r.record("sets", target.sets)
    withExtendedLifetime(cancellable) {}
}
