// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of a type-erased subscriber whose wrapped subscriber has no description of its own.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_description_plain(_ r: Recorder) {
    final class Plain: Subscriber {
        typealias Input = Int
        typealias Failure = Never
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let wrapped = Plain()
    let erased = AnySubscriber(wrapped)
    let text = erased.description
    r.record("isWrappedTypeName", text == String(describing: type(of: wrapped)))
    r.record("isWrappedQualifiedTypeName", text == String(reflecting: type(of: wrapped)))
    r.record("isWrappedInstanceText", text == String(describing: wrapped))
    r.record("isErasedTypeName", text == String(describing: type(of: erased)))
    r.record("isBareName", text == "AnySubscriber")
    r.record("isClosureFormText", text == AnySubscriber<Int, Never>().description)
    r.record("lastDotComponent", text.split(separator: ".").last.map { String($0) })
}
