// SPDX-License-Identifier: Apache-2.0
// cancel() through the Cancellable protocol reaches the conforming type.
import Combine
import ProbeKit

func probe_Combine_Protocols_cancellable_existential(_ r: Recorder) {
    final class Task: Cancellable {
        var cancelled = 0
        func cancel() { cancelled += 1 }
    }
    let task = Task()
    let cancellable: any Cancellable = task
    cancellable.cancel()
    r.record("cancelled", task.cancelled)
}
