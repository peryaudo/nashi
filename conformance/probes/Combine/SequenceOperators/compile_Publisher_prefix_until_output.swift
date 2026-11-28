// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.prefix(untilOutputFrom:) takes any publisher and returns Publishers.PrefixUntilOutput of the receiver and that publisher.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_prefix_until_output(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.PrefixUntilOutput<PassthroughSubject<Int, Oops>, Empty<String, Never>> = upstream.prefix(untilOutputFrom: Empty<String, Never>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ upstream: P, _ publisher: Q) -> Publishers.PrefixUntilOutput<P, Q> { upstream.prefix(untilOutputFrom: publisher) }
    r.record("compiles", true)
}
