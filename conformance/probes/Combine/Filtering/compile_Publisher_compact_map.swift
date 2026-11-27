// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.compactMap(_:) takes an escaping closure to an optional and returns Publishers.CompactMap over the receiver with the wrapped type as its output.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_compact_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.CompactMap<PassthroughSubject<Int, Oops>, String> = upstream.compactMap { x in x > 0 ? "n\(x)" : nil }
        _ = publisher
    }
    r.record("compiles", true)
}
