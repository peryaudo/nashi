// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch.upstream has the type Upstream.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Catch_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let read: (Publishers.Catch<Just<Int>, Just<Int>>) -> Just<Int> = { $0.upstream }
    _ = read
    r.record("compiles", true)
}
