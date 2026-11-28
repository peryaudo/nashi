// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCatch.init(upstream:handler:) takes the upstream and an escaping throwing closure.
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
    let make: (PassthroughSubject<Int, Oops>, @escaping (Oops) throws -> Just<Int>) -> Publishers.TryCatch<PassthroughSubject<Int, Oops>, Just<Int>> = Publishers.TryCatch.init(upstream:handler:)
    let made = Publishers.TryCatch(upstream: PassthroughSubject<Int, Oops>(), handler: { (_: Oops) throws in Just(0) })
    _ = (make, made)
    r.record("compiles", true)
}
