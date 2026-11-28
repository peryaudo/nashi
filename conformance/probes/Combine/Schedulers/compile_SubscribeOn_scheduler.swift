// SPDX-License-Identifier: Apache-2.0
// Compile probe: scheduler of Publishers.SubscribeOn is a let of the scheduler type.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SubscribeOn_scheduler(_ r: Recorder) {
    let path: KeyPath<Publishers.SubscribeOn<Just<Int>, ImmediateScheduler>, ImmediateScheduler> = \Publishers.SubscribeOn<Just<Int>, ImmediateScheduler>.scheduler
    _ = path
    r.record("compiles", true)
}
