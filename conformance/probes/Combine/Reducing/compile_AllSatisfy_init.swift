// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AllSatisfy.init(upstream:predicate:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_AllSatisfy_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) -> Bool) -> Publishers.AllSatisfy<PassthroughSubject<Int, Oops>> = Publishers.AllSatisfy<PassthroughSubject<Int, Oops>>.init(upstream:predicate:)
    _ = make
    r.record("compiles", true)
}
