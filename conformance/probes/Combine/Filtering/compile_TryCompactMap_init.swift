// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCompactMap.init(upstream:transform:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryCompactMap_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) throws -> String?) -> Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String> = Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>.init(upstream:transform:)
    _ = make
    r.record("compiles", true)
}
