// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch.init(upstream:handler:) takes the upstream and an escaping closure from its failure to the new publisher.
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
    let make: (PassthroughSubject<Int, Oops>, @escaping (Oops) -> Just<Int>) -> Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>> = Publishers.Catch.init(upstream:handler:)
    let made = Publishers.Catch(upstream: PassthroughSubject<Int, Oops>(), handler: { (_: Oops) in Just(0) })
    _ = (make, made)
    r.record("compiles", true)
}
