// SPDX-License-Identifier: Apache-2.0
// The identifier Combine gives a class instance is the same at every read.
// The public set observes the same behavior with other inputs in class_identifier_stable.
import Combine
import ProbeKit

func probe_Combine_Protocols_class_identifier_stable_other(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let first = link.combineIdentifier
    link.cancel()
    let second = link.combineIdentifier
    r.record("equal", first == second)
}
