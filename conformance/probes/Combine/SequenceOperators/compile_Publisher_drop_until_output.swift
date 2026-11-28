// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.drop(untilOutputFrom:) takes a publisher of the same failure and any output and returns Publishers.DropUntilOutput of the receiver and that publisher.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_drop_until_output(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, Empty<String, Oops>> = upstream.drop(untilOutputFrom: Empty<String, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ upstream: P, _ publisher: Q) -> Publishers.DropUntilOutput<P, Q> where P.Failure == Q.Failure { upstream.drop(untilOutputFrom: publisher) }
    r.record("compiles", true)
}
