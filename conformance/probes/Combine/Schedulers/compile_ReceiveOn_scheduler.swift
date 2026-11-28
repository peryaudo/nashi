// SPDX-License-Identifier: Apache-2.0
// Compile probe: scheduler of Publishers.ReceiveOn is a let of the scheduler type.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ReceiveOn_scheduler(_ r: Recorder) {
    let path: KeyPath<Publishers.ReceiveOn<Just<Int>, ImmediateScheduler>, ImmediateScheduler> = \Publishers.ReceiveOn<Just<Int>, ImmediateScheduler>.scheduler
    _ = path
    r.record("compiles", true)
}
