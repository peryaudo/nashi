// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.combineLatest(_:_:_:) with two publishers and an escaping closure over their outputs returns Publishers.Map over Publishers.CombineLatest3.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_combine_latest3_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let transform: (Int, String, Int) -> String = { x0, x1, x2 in "\(x0)\(x1)\(x2)" }
        let publisher: Publishers.Map<Publishers.CombineLatest3<PassthroughSubject<Int, Oops>, Empty<String, Oops>, Empty<Int, Oops>>, String> = upstream.combineLatest(Empty<String, Oops>(), Empty<Int, Oops>(), transform)
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher, T>(_ p0: P, _ p1: Q, _ p2: R, _ transform: @escaping (P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.CombineLatest3<P, Q, R>, T> where P.Failure == Q.Failure, Q.Failure == R.Failure { p0.combineLatest(p1, p2, transform) }
    r.record("compiles", true)
}
