// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropWhile.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_DropWhile_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) -> Bool) -> Publishers.DropWhile<PassthroughSubject<Int, Oops>> = Publishers.DropWhile<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
