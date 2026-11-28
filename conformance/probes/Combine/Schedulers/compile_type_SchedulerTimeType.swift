// SPDX-License-Identifier: Apache-2.0
// Compile probe: ImmediateScheduler.SchedulerTimeType is a structure, the type of now.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_type_SchedulerTimeType(_ r: Recorder) {
    let now: ImmediateScheduler.SchedulerTimeType = ImmediateScheduler.shared.now
    _ = now
    r.record("compiles", true)
}
