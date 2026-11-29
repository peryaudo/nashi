// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future is a generic class with the parameters Output and Failure, where Failure is an Error.
import Combine
import ProbeKit

func probe_Combine_Future_compile_type_Future(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let type: Future<Int, TheError>.Type = Future<Int, TheError>.self
    let other: Future<String, Never>.Type = Future<String, Never>.self
    _ = (type, other)
    r.record("compiles", true)
}
