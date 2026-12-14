// SPDX-License-Identifier: Apache-2.0
// Spec memo RL / OQ / DQ.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_dispatch_scheduler(_ r: Recorder) {
    func check(_ scheduler: DispatchQueue) {
        func conforms<S: Scheduler>(_ scheduler: S) where S.SchedulerTimeType == DispatchQueue.SchedulerTimeType,
            S.SchedulerOptions == DispatchQueue.SchedulerOptions {}
        conforms(scheduler)
        let now: DispatchQueue.SchedulerTimeType = scheduler.now
        let tolerance: DispatchQueue.SchedulerTimeType.Stride = scheduler.minimumTolerance
        scheduler.schedule(options: nil) {}
        scheduler.schedule(after: now, tolerance: tolerance, options: nil) {}
        let link: any Cancellable = scheduler.schedule(after: now, interval: .seconds(1), tolerance: tolerance, options: nil) {}
        _ = link
    }
    _ = check
    r.record("compiles", true)
}
