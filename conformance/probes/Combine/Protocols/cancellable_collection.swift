// SPDX-License-Identifier: Apache-2.0
// Cancelling every member of a collection of cancellables.
import Combine
import ProbeKit

func probe_Combine_Protocols_cancellable_collection(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    final class Task: Cancellable {
        var cancelled = 0
        func cancel() { cancelled += 1 }
    }
    let task = Task()
    let link = Link()
    let all: [any Cancellable] = [task, link, task]
    all.forEach { $0.cancel() }
    r.record("taskCancelled", task.cancelled)
    r.record("linkCalls", link.calls)
}
