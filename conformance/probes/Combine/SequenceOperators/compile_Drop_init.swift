// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Drop.init(upstream:count:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Drop_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, Int) -> Publishers.Drop<PassthroughSubject<Int, Oops>> = Publishers.Drop<PassthroughSubject<Int, Oops>>.init(upstream:count:)
    _ = make
    r.record("compiles", true)
}
