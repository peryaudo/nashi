// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.init(upstream:prefix:file:line:) takes an upstream, a String, a StaticString, and a UInt, with no defaults.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_AssertNoFailure_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let make: (Just<Int>, String, StaticString, UInt) -> Publishers.AssertNoFailure<Just<Int>> = Publishers.AssertNoFailure.init(upstream:prefix:file:line:)
    let made = Publishers.AssertNoFailure(upstream: Just(1), prefix: "P", file: "F.swift", line: 1)
    _ = (make, made)
    r.record("compiles", true)
}
