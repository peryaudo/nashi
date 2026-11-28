// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.assertNoFailure(_:file:line:) takes a String, a StaticString, and a UInt, all with defaults, and returns Publishers.AssertNoFailure<Self>, whose failure is Never.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_assert_no_failure(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let plain: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = upstream.assertNoFailure()
        let prefixed: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = upstream.assertNoFailure("P")
        let full: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = upstream.assertNoFailure("P", file: "F.swift", line: 7)
        let failure: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>.Failure.Type = Never.self
        _ = (plain, prefixed, full, failure)
    }
    let prefix: String = ""
    let file: StaticString = "F.swift"
    let line: UInt = 1
    func generic<U: Publisher>(_ upstream: U) -> Publishers.AssertNoFailure<U> { upstream.assertNoFailure(prefix, file: file, line: line) }
    _ = use
    r.record("compiles", true)
}
