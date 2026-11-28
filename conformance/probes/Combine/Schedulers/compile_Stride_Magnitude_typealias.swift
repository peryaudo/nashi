// SPDX-License-Identifier: Apache-2.0
// Compile probe: Magnitude of the stride is Int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_Magnitude_typealias(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(ImmediateScheduler.SchedulerTimeType.Stride.Magnitude.self, Int.self)
    r.record("compiles", true)
}
