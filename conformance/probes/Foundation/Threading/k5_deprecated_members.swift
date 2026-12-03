// SPDX-License-Identifier: Apache-2.0
// K5: the deprecated members (Operation.threadPriority and the three notification names) build and
// can be used.
import Foundation
import ProbeKit

func probe_Foundation_Threading_k5_deprecated_members(_ r: Recorder) {
    let operation = Operation()
    operation.threadPriority = 0.5
    let priority: Double = operation.threadPriority
    let names: [NSNotification.Name] = [.NSThreadWillExit, .NSWillBecomeMultiThreaded, .NSDidBecomeSingleThreaded]
    r.record("names", names.count)
    r.record("priority_read", priority.isFinite)
}
