// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FirstWhere.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_FirstWhere_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) -> Bool) -> Publishers.FirstWhere<PassthroughSubject<Int, Oops>> = Publishers.FirstWhere<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
