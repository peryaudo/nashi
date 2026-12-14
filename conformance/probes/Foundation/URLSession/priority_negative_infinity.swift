// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

func probe_Foundation_URLSession_priority_negative_infinity(_ r: Recorder) {
    let session = URLSession(configuration: .ephemeral)
    defer { session.invalidateAndCancel() }
    let task = session.dataTask(with: URL(string: "nashi-review://session-review.invalid/priority")!)
    task.priority = 0.75
    r.record("before", Double(task.priority))
    task.priority = -Float.infinity
    let priority = task.priority
    r.record("isNaN", priority.isNaN)
    r.record("isInfinite", priority.isInfinite)
    r.record("isNegative", priority.sign == .minus)
    r.record("finiteValue", priority.isFinite ? Double(priority) : nil)
}
