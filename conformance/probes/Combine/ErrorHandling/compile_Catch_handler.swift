// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch.handler has the documented type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Catch_handler(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let get: (Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>>) -> (Oops) -> Just<Int> = { $0.handler }
    _ = get

    r.record("compiles", true)
}
