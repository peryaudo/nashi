// SPDX-License-Identifier: Apache-2.0
// Compile probe: a type conforms to Publisher, which has the primary associated types Output and Failure.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_protocol_Publisher(_ r: Recorder) {
    struct Numbers: Publisher {
        typealias Output = Int
        typealias Failure = Never
        func receive<S>(subscriber: S) where S: Subscriber, Never == S.Failure, Int == S.Input {}
    }
    func need<T: Publisher>(_: T.Type) {}
    func take(_ publisher: some Publisher<Int, Never>) {}
    need(Numbers.self)
    take(Numbers())
    r.record("compiles", true)
}
