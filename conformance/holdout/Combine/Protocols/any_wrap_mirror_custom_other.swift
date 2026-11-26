// SPDX-License-Identifier: Apache-2.0
// The mirror of a type-erased subscriber whose wrapped subscriber has a custom mirror.
// The public set observes the same behavior with other inputs in any_wrap_mirror_custom.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_mirror_custom_other(_ r: Recorder) {
    final class Reflected: Subscriber, CustomReflectable {
        typealias Input = Int
        typealias Failure = Never
        var customMirror: Mirror { Mirror(self, children: ["x": 10, "y": 20]) }
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let erased = AnySubscriber(Reflected())
    let mirror = erased.customMirror
    r.record("subjectType", String(describing: mirror.subjectType))
    r.record("labels", mirror.children.map { $0.label ?? "<nil>" })
    r.record("displayStyle", mirror.displayStyle.map { String(describing: $0) } ?? "nil")
    r.record("values", mirror.children.map { String(describing: $0.value) })
}
