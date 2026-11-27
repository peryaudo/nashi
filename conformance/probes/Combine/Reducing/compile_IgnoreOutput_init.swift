// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.IgnoreOutput.init(upstream:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_IgnoreOutput_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>) -> Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>> = Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
