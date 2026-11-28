// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.SubscribeOn is a let of the upstream type.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_SubscribeOn_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.SubscribeOn<Just<Int>, ImmediateScheduler>, Just<Int>> = \Publishers.SubscribeOn<Just<Int>, ImmediateScheduler>.upstream
    _ = path
    r.record("compiles", true)
}
