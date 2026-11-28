// SPDX-License-Identifier: Apache-2.0
// Compile probe: options of Publishers.SubscribeOn is a let of the optional options of the scheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SubscribeOn_options(_ r: Recorder) {
    let path: KeyPath<Publishers.SubscribeOn<Just<Int>, ImmediateScheduler>, ImmediateScheduler.SchedulerOptions?> = \Publishers.SubscribeOn<Just<Int>, ImmediateScheduler>.options
    _ = path
    r.record("compiles", true)
}
