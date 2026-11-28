// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropUntilOutput.init(upstream:other:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_DropUntilOutput_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>) -> Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>> = Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.init(upstream:other:)
    _ = make
    r.record("compiles", true)
}
