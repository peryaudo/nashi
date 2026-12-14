// SPDX-License-Identifier: Apache-2.0
// Spec memo RL / OQ / DQ.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_operation_scheduler(_ r: Recorder) {
    func check(_ scheduler: OperationQueue) {
        func conforms<S: Scheduler>(_ scheduler: S) where S.SchedulerTimeType == OperationQueue.SchedulerTimeType,
            S.SchedulerOptions == OperationQueue.SchedulerOptions {}
        conforms(scheduler)
        let now: OperationQueue.SchedulerTimeType = scheduler.now
        let tolerance: OperationQueue.SchedulerTimeType.Stride = scheduler.minimumTolerance
        scheduler.schedule(options: nil) {}
        scheduler.schedule(after: now, tolerance: tolerance, options: nil) {}
        let link: any Cancellable = scheduler.schedule(after: now, interval: .seconds(1), tolerance: tolerance, options: nil) {}
        _ = link
    }
    _ = check
    r.record("compiles", true)
}
