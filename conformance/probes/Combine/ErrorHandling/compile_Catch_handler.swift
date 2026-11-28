// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch.handler has the type (Upstream.Failure) -> NewPublisher.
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
    let read: (Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>>) -> (Oops) -> Just<Int> = { $0.handler }
    _ = read
    r.record("compiles", true)
}
