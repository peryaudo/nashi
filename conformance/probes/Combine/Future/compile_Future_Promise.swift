// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future.Promise is the function type that takes a Result<Output, Failure> and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Future_compile_Future_Promise(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let promise: Future<Int, TheError>.Promise = { (_: Result<Int, TheError>) in }
    let plain: (Result<Int, TheError>) -> Void = promise
    let back: Future<Int, TheError>.Promise = plain
    _ = back
    r.record("compiles", true)
}
