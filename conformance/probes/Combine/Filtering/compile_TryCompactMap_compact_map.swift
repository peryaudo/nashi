// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCompactMap.compactMap(_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryCompactMap_compact_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ publisher: Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>) {
        let fused: Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, Int> = publisher.compactMap { y in if y.isEmpty { throw Oops.boom }; return y.count > 1 ? y.count : nil }
        _ = fused
    }
    r.record("compiles", true)
}
