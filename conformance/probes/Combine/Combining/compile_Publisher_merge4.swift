// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.merge(with:_:_:) with three publishers of the same output and failure returns Publishers.Merge4 of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_merge4(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Merge4<PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = upstream.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher, S: Publisher>(_ p0: P, _ p1: Q, _ p2: R, _ p3: S) -> Publishers.Merge4<P, Q, R, S> where P.Failure == Q.Failure, P.Output == Q.Output, Q.Failure == R.Failure, Q.Output == R.Output, R.Failure == S.Failure, R.Output == S.Output { p0.merge(with: p1, p2, p3) }
    r.record("compiles", true)
}
