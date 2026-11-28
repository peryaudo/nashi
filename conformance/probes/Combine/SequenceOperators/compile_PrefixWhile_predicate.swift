// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefixWhile.predicate has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_PrefixWhile_predicate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.PrefixWhile<PassthroughSubject<Int, Oops>>) -> ((Int) -> Bool) = { $0.predicate }
    _ = get
    r.record("compiles", true)
}
