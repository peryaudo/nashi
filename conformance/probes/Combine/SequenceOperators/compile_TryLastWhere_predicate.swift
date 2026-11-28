// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryLastWhere.predicate has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_TryLastWhere_predicate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.TryLastWhere<PassthroughSubject<Int, Oops>>) -> ((Int) throws -> Bool) = { $0.predicate }
    _ = get
    r.record("compiles", true)
}
