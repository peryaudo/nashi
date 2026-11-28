// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.init(upstream:prefix:file:line:) has the documented type.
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

    let make: (PassthroughSubject<Int, Oops>, String, StaticString, UInt) -> Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>.init(upstream:prefix:file:line:)
    _ = make

    r.record("compiles", true)
}
