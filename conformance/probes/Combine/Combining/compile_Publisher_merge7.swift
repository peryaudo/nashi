// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.merge(with:_:_:_:_:_:) with six publishers of the same output and failure returns Publishers.Merge7 of the receiver and them.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_merge7(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Merge7<PassthroughSubject<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>, Empty<Int, Oops>> = upstream.merge(with: Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>(), Empty<Int, Oops>())
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher, S: Publisher, T: Publisher, U: Publisher, V: Publisher>(_ p0: P, _ p1: Q, _ p2: R, _ p3: S, _ p4: T, _ p5: U, _ p6: V) -> Publishers.Merge7<P, Q, R, S, T, U, V> where P.Failure == Q.Failure, P.Output == Q.Output, Q.Failure == R.Failure, Q.Output == R.Output, R.Failure == S.Failure, R.Output == S.Output, S.Failure == T.Failure, S.Output == T.Output, T.Failure == U.Failure, T.Output == U.Output, U.Failure == V.Failure, U.Output == V.Output { p0.merge(with: p1, p2, p3, p4, p5, p6) }
    r.record("compiles", true)
}
