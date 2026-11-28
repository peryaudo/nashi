// SPDX-License-Identifier: Apache-2.0
// Compile probe: options of Publishers.ReceiveOn is a let of the optional options of the scheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ReceiveOn_options(_ r: Recorder) {
    let path: KeyPath<Publishers.ReceiveOn<Just<Int>, ImmediateScheduler>, ImmediateScheduler.SchedulerOptions?> = \Publishers.ReceiveOn<Just<Int>, ImmediateScheduler>.options
    _ = path
    r.record("compiles", true)
}
