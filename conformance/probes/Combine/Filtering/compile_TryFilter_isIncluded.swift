// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryFilter.isIncluded has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryFilter_isIncluded(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryFilter<PassthroughSubject<Int, Oops>>) -> ((Int) throws -> Bool) = { $0.isIncluded }
    _ = get
    r.record("compiles", true)
}
