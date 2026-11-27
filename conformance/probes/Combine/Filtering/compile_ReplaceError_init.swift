// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReplaceError.init(upstream:output:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_ReplaceError_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, Int) -> Publishers.ReplaceError<PassthroughSubject<Int, Oops>> = Publishers.ReplaceError<PassthroughSubject<Int, Oops>>.init(upstream:output:)
    _ = make
    r.record("compiles", true)
}
