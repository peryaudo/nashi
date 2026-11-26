// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the mirror of a type-erased subscriber whose wrapped subscriber has no custom mirror.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_mirror_plain(_ r: Recorder) {
    final class Plain: Subscriber {
        typealias Input = Int
        typealias Failure = Never
        var first = 1
        var second = "two"
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let erased = AnySubscriber(Plain())
    let mirror = erased.customMirror
    r.record("subjectType", String(describing: mirror.subjectType))
    r.record("labels", mirror.children.map { $0.label ?? "<nil>" })
    r.record("displayStyle", mirror.displayStyle.map { String(describing: $0) } ?? "nil")
}
