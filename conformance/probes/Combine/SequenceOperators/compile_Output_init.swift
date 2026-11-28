// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Output.init(upstream:range:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Output_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, CountableRange<Int>) -> Publishers.Output<PassthroughSubject<Int, Oops>> = Publishers.Output<PassthroughSubject<Int, Oops>>.init(upstream:range:)
    _ = make
    r.record("compiles", true)
}
