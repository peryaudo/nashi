// SPDX-License-Identifier: Apache-2.0
// Spec memo RL / OQ / DQ.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_run_loop_scheduler(_ r: Recorder) {
    func check(_ scheduler: RunLoop) {
        func conforms<S: Scheduler>(_ scheduler: S) where S.SchedulerTimeType == RunLoop.SchedulerTimeType,
            S.SchedulerOptions == RunLoop.SchedulerOptions {}
        conforms(scheduler)
        let now: RunLoop.SchedulerTimeType = scheduler.now
        let tolerance: RunLoop.SchedulerTimeType.Stride = scheduler.minimumTolerance
        scheduler.schedule(options: nil) {}
        scheduler.schedule(after: now, tolerance: tolerance, options: nil) {}
        let link: any Cancellable = scheduler.schedule(after: now, interval: .seconds(1), tolerance: tolerance, options: nil) {}
        _ = link
    }
    _ = check
    r.record("compiles", true)
}
