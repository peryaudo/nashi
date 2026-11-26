// SPDX-License-Identifier: Apache-2.0
// The identifier of a class instance read through the protocol.
import Combine
import ProbeKit

func probe_Combine_Protocols_class_identifier_through_existential(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let erased: any CustomCombineIdentifierConvertible = link
    let subscription: any Subscription = link
    r.record("existentialEqual", erased.combineIdentifier == link.combineIdentifier)
    r.record("subscriptionEqual", subscription.combineIdentifier == link.combineIdentifier)
}
