// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.merge(with:_:) with two publishers of the same output and failure returns Publishers.Merge3 of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_merge3(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Merge3<PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = upstream.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher>(_ p0: P, _ p1: Q, _ p2: R) -> Publishers.Merge3<P, Q, R> where P.Failure == Q.Failure, P.Output == Q.Output, Q.Failure == R.Failure, Q.Output == R.Output { p0.merge(with: p1, p2) }
    r.record("compiles", true)
}
