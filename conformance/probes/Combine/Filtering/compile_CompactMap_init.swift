// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CompactMap.init(upstream:transform:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_CompactMap_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) -> String?) -> Publishers.CompactMap<PassthroughSubject<Int, Oops>, String> = Publishers.CompactMap<PassthroughSubject<Int, Oops>, String>.init(upstream:transform:)
    _ = make
    r.record("compiles", true)
}
