// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.combineLatest(_:_:_:_:) with three publishers and an escaping closure over their outputs returns Publishers.Map over Publishers.CombineLatest4.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_combine_latest4_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let transform: (Int, String, Int, String) -> String = { x0, x1, x2, x3 in "\(x0)\(x1)\(x2)\(x3)" }
        let publisher: Publishers.Map<Publishers.CombineLatest4<PassthroughSubject<Int, Oops>, Empty<String, Oops>, Empty<Int, Oops>, Empty<String, Oops>>, String> = upstream.combineLatest(Empty<String, Oops>(), Empty<Int, Oops>(), Empty<String, Oops>(), transform)
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, R: Publisher, S: Publisher, T>(_ p0: P, _ p1: Q, _ p2: R, _ p3: S, _ transform: @escaping (P.Output, Q.Output, R.Output, S.Output) -> T) -> Publishers.Map<Publishers.CombineLatest4<P, Q, R, S>, T> where P.Failure == Q.Failure, Q.Failure == R.Failure, R.Failure == S.Failure { p0.combineLatest(p1, p2, p3, transform) }
    r.record("compiles", true)
}
