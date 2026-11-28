// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.First.init(upstream:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_First_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>) -> Publishers.First<PassthroughSubject<Int, Oops>> = Publishers.First<PassthroughSubject<Int, Oops>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
