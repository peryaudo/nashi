// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(_:) takes an escaping closure alone.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Scheduler_schedule(_ r: Recorder) {
    func use<S: Scheduler>(_: S.Type) {
        let function: (S) -> (@escaping () -> Void) -> Void = S.schedule(_:)
        _ = function
    }
    use(ImmediateScheduler.self)
    r.record("compiles", true)
}
