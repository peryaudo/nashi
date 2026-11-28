// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.prefix has the type String.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_AssertNoFailure_prefix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let read: (Publishers.AssertNoFailure<Just<Int>>) -> String = { $0.prefix }
    _ = read
    r.record("compiles", true)
}
