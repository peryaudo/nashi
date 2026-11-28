// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryPrefixWhile.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_TryPrefixWhile_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) throws -> Bool) -> Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>> = Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
