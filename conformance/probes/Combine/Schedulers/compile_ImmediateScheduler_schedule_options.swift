// SPDX-License-Identifier: Apache-2.0
// Compile probe: schedule(options:_:) of ImmediateScheduler takes Never? and an escaping closure.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_ImmediateScheduler_schedule_options(_ r: Recorder) {
    let function: (ImmediateScheduler) -> (ImmediateScheduler.SchedulerOptions?, @escaping () -> Void) -> Void = ImmediateScheduler.schedule(options:_:)
    _ = function
    r.record("compiles", true)
}
