// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(subscriber:) takes any subscriber whose Input and Failure match.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Publisher_receive_subscriber(_ r: Recorder) {
    func call<T: Publisher, S: Subscriber>(_ publisher: T, _ subscriber: S) where T.Output == S.Input, T.Failure == S.Failure {
        let result: Void = publisher.receive(subscriber: subscriber)
        _ = result
    }
    r.record("compiles", true)
}
