// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Filter.isIncluded has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Filter_isIncluded(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.Filter<PassthroughSubject<Int, Oops>>) -> ((Int) -> Bool) = { $0.isIncluded }
    _ = get
    r.record("compiles", true)
}
