// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.combineLatest(_:_:) with two publishers of the same failure and any output returns Publishers.CombineLatest3 of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_combine_latest3(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.CombineLatest3<PassthroughSubject<Int, Oops>, Empty<String, Oops>, Empty<Int, Oops>> = upstream.combineLatest(Empty<String, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher>(_ p0: P, _ p1: Q, _ p2: R) -> Publishers.CombineLatest3<P, Q, R> where P.Failure == Q.Failure, Q.Failure == R.Failure { p0.combineLatest(p1, p2) }
    r.record("compiles", true)
}
