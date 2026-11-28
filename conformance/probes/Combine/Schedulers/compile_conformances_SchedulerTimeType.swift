// SPDX-License-Identifier: Apache-2.0
// Compile probe: the time type is Strideable by the stride, so Comparable and Equatable.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_conformances_SchedulerTimeType(_ r: Recorder) {
    func need<T: Strideable & Comparable & Equatable>(_: T.Type) where T.Stride == ImmediateScheduler.SchedulerTimeType.Stride {}
    need(ImmediateScheduler.SchedulerTimeType.self)
    r.record("compiles", true)
}
