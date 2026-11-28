// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static requirement milliseconds(_:) of SchedulerTimeIntervalConvertible takes an Int and returns Self.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SchedulerTimeIntervalConvertible_milliseconds(_ r: Recorder) {
    func use<T: SchedulerTimeIntervalConvertible>(_: T.Type) {
        let function: (Int) -> T = T.milliseconds(_:)
        _ = function
    }
    use(ImmediateScheduler.SchedulerTimeType.Stride.self)
    r.record("compiles", true)
}
