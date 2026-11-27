// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Count.init(upstream:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Count_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>) -> Publishers.Count<PassthroughSubject<Int, Oops>> = Publishers.Count<PassthroughSubject<Int, Oops>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
