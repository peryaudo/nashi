// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCompactMap.transform has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryCompactMap_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>) -> ((Int) throws -> String?) = { $0.transform }
    _ = get
    r.record("compiles", true)
}
