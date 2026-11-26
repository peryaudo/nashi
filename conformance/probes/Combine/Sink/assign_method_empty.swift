// SPDX-License-Identifier: Apache-2.0
// assign(to:on:) on Empty writes nothing, and the completion lets go of the object.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_method_empty(_ r: Recorder) {
    final class Target {
        var number = 0 { didSet { sets += 1 } }
        var label = "" { didSet { sets += 1 } }
        var maybe: Int? = nil
        var sets = 0
    }
    weak var weakTarget: Target?
    var sets = -1
    func attach() -> AnyCancellable {
        let target = Target()
        weakTarget = target
        let cancellable = Empty<Int, Never>().assign(to: \Target.number, on: target)
        sets = target.sets
        return cancellable
    }
    let cancellable = attach()
    r.record("sets", sets)
    r.record("alive after", weakTarget != nil)
    withExtendedLifetime(cancellable) {}
}
