// SPDX-License-Identifier: Apache-2.0
// Compile probe: ImmediateScheduler is a structure whose shared instance has its type.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_type_ImmediateScheduler(_ r: Recorder) {
    let scheduler: ImmediateScheduler = ImmediateScheduler.shared
    var copy = scheduler
    copy = ImmediateScheduler.shared
    _ = copy
    r.record("compiles", true)
}
