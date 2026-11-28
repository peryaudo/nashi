// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.assertNoFailure(_:file:line:) with all arguments and with the defaults returns Publishers.AssertNoFailure of the receiver, whose Failure is Never.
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

    func use(_ upstream: PassthroughSubject<Int, Oops>) -> AnyCancellable {
        let full: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = upstream.assertNoFailure("P", file: "F.swift", line: 7)
        let plain: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = upstream.assertNoFailure()
        let onlyPrefix: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>> = upstream.assertNoFailure("P")
        _ = (full, onlyPrefix)
        return plain.sink(receiveValue: { _ in })
    }
    func generic<U: Publisher>(_ upstream: U) -> Publishers.AssertNoFailure<U> { upstream.assertNoFailure() }
    _ = generic(Just(1))

    r.record("compiles", true)
}
