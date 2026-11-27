// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCompactMap.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryCompactMap_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
