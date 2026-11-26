// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes any subscriber and takes over its Input and Failure.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_AnySubscriber_init_subscriber(_ r: Recorder) {
    func erase<S: Subscriber>(_ subscriber: S) -> AnySubscriber<S.Input, S.Failure> {
        AnySubscriber(subscriber)
    }
    r.record("compiles", true)
}
