// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.zip(_:_:) with a publisher and an escaping closure over their outputs returns Publishers.Map over Publishers.Zip.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Publisher_zip_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let transform: (Int, String) -> String = { x0, x1 in "\(x0)\(x1)" }
        let publisher: Publishers.Map<Publishers.Zip<PassthroughSubject<Int, Oops>, Empty<String, Oops>>, String> = upstream.zip(Empty<String, Oops>(), transform)
        _ = publisher
    }
    func generic<P: Publisher, Q: Publisher, T>(_ p0: P, _ p1: Q, _ transform: @escaping (P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.Zip<P, Q>, T> where P.Failure == Q.Failure { p0.zip(p1, transform) }
    r.record("compiles", true)
}
