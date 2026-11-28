// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FirstWhere.predicate has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_FirstWhere_predicate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.FirstWhere<PassthroughSubject<Int, Oops>>) -> ((Int) -> Bool) = { $0.predicate }
    _ = get
    r.record("compiles", true)
}
