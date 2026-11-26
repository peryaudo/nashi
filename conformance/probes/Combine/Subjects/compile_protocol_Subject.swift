// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class conforms to Subject by the three send methods and receive(subscriber:); Subject inherits Publisher, is bound to classes, and has Output and Failure as primary associated types.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_protocol_Subject(_ r: Recorder) {
    final class Relay: Subject {
        typealias Output = Int
        typealias Failure = Never
        func send(_ value: Int) {}
        func send(completion: Subscribers.Completion<Never>) {}
        func send(subscription: any Subscription) {}
        func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Never {}
    }
    func needBoth<T: AnyObject & Publisher>(_: T.Type) {}
    func need<T: Subject>(_: T.Type) { needBoth(T.self) }
    need(Relay.self)
    func take(_ subject: some Subject<Int, Never>) {}
    take(Relay())
    r.record("compiles", true)
}
