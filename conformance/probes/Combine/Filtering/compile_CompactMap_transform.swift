// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CompactMap.transform has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_CompactMap_transform(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.CompactMap<PassthroughSubject<Int, Oops>, String>) -> ((Int) -> String?) = { $0.transform }
    _ = get
    r.record("compiles", true)
}
