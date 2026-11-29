// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether multicast(_:) builds with a trailing closure whose subject type comes from its body alone, and multicast(subject:) with a CurrentValueSubject and with a subject class of the probe (memo item K6).
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_multicast_forms(_ r: Recorder) {
    final class Mine: Subject {
        typealias Output = Int
        typealias Failure = Never
        let inner = PassthroughSubject<Int, Never>()
        func send(_ value: Int) {
            inner.send(value)
        }
        func send(completion: Subscribers.Completion<Never>) {
            inner.send(completion: completion)
        }
        func send(subscription: any Subscription) {
            subscription.request(.unlimited)
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Never {
            inner.receive(subscriber: subscriber)
        }
    }
    func use() {
        let a = Just(1).multicast { PassthroughSubject() }
        let b = Just(1).multicast(subject: CurrentValueSubject(0))
        let c = Just(1).multicast(subject: Mine())
        let typedA: Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>> = a
        let typedB: Publishers.Multicast<Just<Int>, CurrentValueSubject<Int, Never>> = b
        let typedC: Publishers.Multicast<Just<Int>, Mine> = c
        _ = (typedA, typedB, typedC)
    }
    _ = use
    r.record("compiles", true)
}
