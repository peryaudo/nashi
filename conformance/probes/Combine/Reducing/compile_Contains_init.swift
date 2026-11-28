// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Contains.init(upstream:output:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Contains_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, Int) -> Publishers.Contains<PassthroughSubject<Int, Oops>> = Publishers.Contains<PassthroughSubject<Int, Oops>>.init(upstream:output:)
    _ = make
    r.record("compiles", true)
}
