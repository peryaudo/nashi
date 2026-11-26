// SPDX-License-Identifier: Apache-2.0
// assign(to:on:) of a publisher of optionals writes to an optional property.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_optional_property(_ r: Recorder) {
    final class Target {
        var number = 0 { didSet { sets += 1 } }
        var label = "" { didSet { sets += 1 } }
        var maybe: Int? = nil
        var sets = 0
    }
    let target = Target()
    let first = Just<Int?>(4).assign(to: \Target.maybe, on: target)
    r.record("after value", target.maybe)
    let second = Just<Int?>(nil).assign(to: \Target.maybe, on: target)
    r.record("after nil", target.maybe)
    withExtendedLifetime((first, second)) {}
}
