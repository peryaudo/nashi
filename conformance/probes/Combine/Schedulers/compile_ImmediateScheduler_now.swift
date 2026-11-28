// SPDX-License-Identifier: Apache-2.0
// Compile probe: now of ImmediateScheduler is a read-only property of its time type.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_now(_ r: Recorder) {
    let path: KeyPath<ImmediateScheduler, ImmediateScheduler.SchedulerTimeType> = \ImmediateScheduler.now
    _ = path
    r.record("compiles", true)
}
