// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ContainsWhere.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_ContainsWhere_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) -> Bool) -> Publishers.ContainsWhere<PassthroughSubject<Int, Oops>> = Publishers.ContainsWhere<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
