// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCatch.init(upstream:handler:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_TryCatch_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let make: (PassthroughSubject<Int, Oops>, @escaping (Oops) throws -> Just<Int>) -> Publishers.TryCatch<PassthroughSubject<Int, Oops>, Just<Int>> = Publishers.TryCatch<PassthroughSubject<Int, Oops>, Just<Int>>.init(upstream:handler:)
    _ = make

    r.record("compiles", true)
}
