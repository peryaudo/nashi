// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(_:) takes an Input and returns a demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriber_receive_input(_ r: Recorder) {
    func call<T: Subscriber>(_ subscriber: T, _ input: T.Input) -> Subscribers.Demand {
        subscriber.receive(input)
    }
    r.record("compiles", true)
}
