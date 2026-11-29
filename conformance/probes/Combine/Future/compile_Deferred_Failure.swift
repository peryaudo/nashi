// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred.Failure is the Failure of the publisher it makes (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Deferred_Failure(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let never: (Deferred<Just<Int>>.Failure) -> Never = { $0 }
    let error: (Deferred<Fail<Int, TheError>>.Failure) -> TheError = { $0 }
    _ = (never, error)
    r.record("compiles", true)
}
