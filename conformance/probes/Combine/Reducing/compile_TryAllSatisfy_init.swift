// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryAllSatisfy.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_TryAllSatisfy_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) throws -> Bool) -> Publishers.TryAllSatisfy<PassthroughSubject<Int, Oops>> = Publishers.TryAllSatisfy<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
