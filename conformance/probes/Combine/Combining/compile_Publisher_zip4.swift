// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.zip(_:_:_:) with three publishers of the same failure and any output returns Publishers.Zip4 of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_zip4(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Zip4<PassthroughSubject<Int, Oops>, Empty<String, Oops>, Empty<Int, Oops>, Empty<String, Oops>> = upstream.zip(Empty<String, Oops>(), Empty<Int, Oops>(), Empty<String, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher, S: Publisher>(_ p0: P, _ p1: Q, _ p2: R, _ p3: S) -> Publishers.Zip4<P, Q, R, S> where P.Failure == Q.Failure, Q.Failure == R.Failure, R.Failure == S.Failure { p0.zip(p1, p2, p3) }
    r.record("compiles", true)
}
