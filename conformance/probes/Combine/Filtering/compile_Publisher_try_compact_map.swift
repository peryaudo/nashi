// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryCompactMap(_:) takes an escaping closure to an optional that can throw and returns Publishers.TryCompactMap over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_try_compact_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String> = upstream.tryCompactMap { x in if x < 0 { throw Oops.boom }; return x > 0 ? "n\(x)" : nil }
        _ = publisher
    }
    r.record("compiles", true)
}
