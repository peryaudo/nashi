// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.merge(with:) with a publisher of the same output and failure returns Publishers.Merge of the receiver and it.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_merge(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Merge<PassthroughSubject<Int, Oops>, Empty<Int, Oops>> = upstream.merge(with: Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ p0: P, _ p1: Q) -> Publishers.Merge<P, Q> where P.Failure == Q.Failure, P.Output == Q.Output { p0.merge(with: p1) }
    r.record("compiles", true)
}
