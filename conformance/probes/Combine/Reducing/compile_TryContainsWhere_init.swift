// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryContainsWhere.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryContainsWhere_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) throws -> Bool) -> Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>> = Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
