// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryDropWhile.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_TryDropWhile_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) throws -> Bool) -> Publishers.TryDropWhile<PassthroughSubject<Int, Oops>> = Publishers.TryDropWhile<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
