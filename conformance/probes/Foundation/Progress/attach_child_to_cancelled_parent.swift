// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_attach_child_to_cancelled_parent(_ r: Recorder) {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress.discreteProgress(totalUnitCount: 5)
    let cancellation = DispatchSemaphore(value: 0)
    let pausing = DispatchSemaphore(value: 0)
    child.cancellationHandler = { cancellation.signal() }
    child.pausingHandler = { pausing.signal() }
    parent.cancel()
    parent.addChild(child, withPendingUnitCount: 4)
    r.record("cancelled", child.isCancelled)
    r.record("paused", child.isPaused)
    r.record("cancellationDelivered", cancellation.wait(timeout: .now() + 0.15) == .success)
    r.record("pausingDelivered", pausing.wait(timeout: .now() + 0.15) == .success)
}
