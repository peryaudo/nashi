// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.zip(_:) with a publisher of the same failure and any output returns Publishers.Zip of the receiver and it.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_zip(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Zip<PassthroughSubject<Int, Oops>, Empty<String, Oops>> = upstream.zip(Empty<String, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher>(_ p0: P, _ p1: Q) -> Publishers.Zip<P, Q> where P.Failure == Q.Failure { p0.zip(p1) }
    r.record("compiles", true)
}
