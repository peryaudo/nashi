// SPDX-License-Identifier: Apache-2.0
// Compile probe: tryCatch(_:) gives a publisher whose Failure is any Error also when both failures are Never.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_try_catch_both_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let made: Publishers.TryCatch<Just<Int>, Just<Int>> = Just(1).tryCatch { _ in Just(2) }
    let failure: (any Error).Type = Publishers.TryCatch<Just<Int>, Just<Int>>.Failure.self
    func needsError<P: Publisher>(_: P) where P.Failure == any Error {}
    needsError(made)
    _ = failure

    r.record("compiles", true)
}
