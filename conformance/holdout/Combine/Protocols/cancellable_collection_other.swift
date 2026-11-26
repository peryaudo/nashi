// SPDX-License-Identifier: Apache-2.0
// Cancelling every member of a collection of cancellables.
// The public set observes the same behavior with other inputs in cancellable_collection.
import Combine
import ProbeKit

func probe_Combine_Protocols_cancellable_collection_other(_ r: Recorder) {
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
    let all: [any Cancellable] = [link, link, task, link, task, task, task]
    for cancellable in all.reversed() { cancellable.cancel() }
    r.record("taskCancelled", task.cancelled)
    r.record("linkCalls", link.calls)
}
