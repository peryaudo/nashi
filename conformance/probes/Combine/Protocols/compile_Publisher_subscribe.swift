// SPDX-License-Identifier: Apache-2.0
// Compile probe: subscribe(_:) takes any subscriber whose Input and Failure match and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Publisher_subscribe(_ r: Recorder) {
    func call<T: Publisher, S: Subscriber>(_ publisher: T, _ subscriber: S) where T.Output == S.Input, T.Failure == S.Failure {
        let result: Void = publisher.subscribe(subscriber)
        _ = result
    }
    r.record("compiles", true)
}
