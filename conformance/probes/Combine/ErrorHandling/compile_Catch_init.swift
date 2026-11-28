// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch.init(upstream:handler:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Catch_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let make: (PassthroughSubject<Int, Oops>, @escaping (Oops) -> Just<Int>) -> Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>> = Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>>.init(upstream:handler:)
    _ = make

    r.record("compiles", true)
}
