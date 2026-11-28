// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static requirement seconds(_:) of SchedulerTimeIntervalConvertible takes an Double and returns Self.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SchedulerTimeIntervalConvertible_seconds_double(_ r: Recorder) {
    func use<T: SchedulerTimeIntervalConvertible>(_: T.Type) {
        let function: (Double) -> T = T.seconds(_:)
        _ = function
    }
    use(ImmediateScheduler.SchedulerTimeType.Stride.self)
    r.record("compiles", true)
}
