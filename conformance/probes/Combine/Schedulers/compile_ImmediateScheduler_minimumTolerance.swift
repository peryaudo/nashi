// SPDX-License-Identifier: Apache-2.0
// Compile probe: minimumTolerance of ImmediateScheduler is a read-only property of its stride.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_minimumTolerance(_ r: Recorder) {
    let path: KeyPath<ImmediateScheduler, ImmediateScheduler.SchedulerTimeType.Stride> = \ImmediateScheduler.minimumTolerance
    _ = path
    r.record("compiles", true)
}
