// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCatch.handler has the type (Upstream.Failure) throws -> NewPublisher.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_TryCatch_handler(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let read: (Publishers.TryCatch<PassthroughSubject<Int, Oops>, Just<Int>>) -> (Oops) throws -> Just<Int> = { $0.handler }
    _ = read
    r.record("compiles", true)
}
