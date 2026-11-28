// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.combineLatest(_:) with a publisher of the same failure and any output returns Publishers.CombineLatest of the receiver and it.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_combine_latest(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.CombineLatest<PassthroughSubject<Int, Oops>, Empty<String, Oops>> = upstream.combineLatest(Empty<String, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ p0: P, _ p1: Q) -> Publishers.CombineLatest<P, Q> where P.Failure == Q.Failure { p0.combineLatest(p1) }
    r.record("compiles", true)
}
