// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.RemoveDuplicates.predicate has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_RemoveDuplicates_predicate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>>) -> ((Int, Int) -> Bool) = { $0.predicate }
    _ = get
    r.record("compiles", true)
}
