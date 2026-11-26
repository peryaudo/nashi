// SPDX-License-Identifier: Apache-2.0
// cancel() called through a generic parameter constrained to Cancellable.
import Combine
import ProbeKit

func probe_Combine_Protocols_cancellable_generic_parameter(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    func stop<C: Cancellable>(_ value: C) { value.cancel() }
    let link = Link()
    stop(link)
    r.record("calls", link.calls)
}
