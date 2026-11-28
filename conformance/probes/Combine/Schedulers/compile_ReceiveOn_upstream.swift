// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.ReceiveOn is a let of the upstream type.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ReceiveOn_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.ReceiveOn<Just<Int>, ImmediateScheduler>, Just<Int>> = \Publishers.ReceiveOn<Just<Int>, ImmediateScheduler>.upstream
    _ = path
    r.record("compiles", true)
}
