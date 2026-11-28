// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) of the stride takes an Int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_Stride_init(_ r: Recorder) {
    let function: (Int) -> ImmediateScheduler.SchedulerTimeType.Stride = ImmediateScheduler.SchedulerTimeType.Stride.init(_:)
    _ = function
    r.record("compiles", true)
}
