// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Concatenate.init(prefix:suffix:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Concatenate_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>) -> Publishers.Concatenate<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>> = Publishers.Concatenate<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>>.init(prefix:suffix:)
    _ = make
    r.record("compiles", true)
}
