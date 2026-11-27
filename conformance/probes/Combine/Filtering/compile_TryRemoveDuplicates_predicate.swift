// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryRemoveDuplicates.predicate has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryRemoveDuplicates_predicate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>) -> ((Int, Int) throws -> Bool) = { $0.predicate }
    _ = get
    r.record("compiles", true)
}
