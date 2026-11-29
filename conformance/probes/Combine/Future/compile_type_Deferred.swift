// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred is a generic structure over a Publisher.
import Combine
import ProbeKit

func probe_Combine_Future_compile_type_Deferred(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let type: Deferred<Just<Int>>.Type = Deferred<Just<Int>>.self
    let other: Deferred<Future<Int, TheError>>.Type = Deferred<Future<Int, TheError>>.self
    _ = (type, other)
    r.record("compiles", true)
}
