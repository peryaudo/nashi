// SPDX-License-Identifier: Apache-2.0
// Compile probe: ImmediateScheduler.SchedulerOptions is Never.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_SchedulerOptions(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(ImmediateScheduler.SchedulerOptions.self, Never.self)
    r.record("compiles", true)
}
