// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CompactMap.compactMap(_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_CompactMap_compact_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ publisher: Publishers.CompactMap<PassthroughSubject<Int, Oops>, String>) {
        let fused: Publishers.CompactMap<PassthroughSubject<Int, Oops>, Int> = publisher.compactMap { y in y.isEmpty ? nil : y.count }
        _ = fused
    }
    r.record("compiles", true)
}
