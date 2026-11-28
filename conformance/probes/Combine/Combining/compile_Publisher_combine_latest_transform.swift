// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.combineLatest(_:_:) with a publisher and an escaping closure over their outputs returns Publishers.Map over Publishers.CombineLatest.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_combine_latest_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let transform: (Int, String) -> String = { x0, x1 in "\(x0)\(x1)" }
        let publisher: Publishers.Map<Publishers.CombineLatest<PassthroughSubject<Int, Oops>, Empty<String, Oops>>, String> = upstream.combineLatest(Empty<String, Oops>(), transform)
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, T>(_ p0: P, _ p1: Q, _ transform: @escaping (P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.CombineLatest<P, Q>, T> where P.Failure == Q.Failure { p0.combineLatest(p1, transform) }
    r.record("compiles", true)
}
