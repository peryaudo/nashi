// SPDX-License-Identifier: Apache-2.0
// Compile probe: shared is a static property of the type ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_shared(_ r: Recorder) {
    let function: () -> ImmediateScheduler = { ImmediateScheduler.shared }
    let shared: ImmediateScheduler = ImmediateScheduler.shared
    _ = (function, shared)
    r.record("compiles", true)
}
