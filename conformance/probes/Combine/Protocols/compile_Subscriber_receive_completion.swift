// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(completion:) takes a completion of the subscriber's Failure.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriber_receive_completion(_ r: Recorder) {
    func call<T: Subscriber>(_ subscriber: T, _ completion: Subscribers.Completion<T.Failure>) {
        let result: Void = subscriber.receive(completion: completion)
        _ = result
    }
    r.record("compiles", true)
}
