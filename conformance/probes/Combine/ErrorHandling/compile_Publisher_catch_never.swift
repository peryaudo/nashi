// SPDX-License-Identifier: Apache-2.0
// Compile probe: catch(_:) whose closure returns a Just gives a publisher whose Failure is Never, so sink(receiveValue:) builds on it.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_catch_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    func use(_ upstream: PassthroughSubject<Int, Oops>) -> AnyCancellable {
        let made: Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>> = upstream.catch { _ in Just(0) }
        return made.sink(receiveValue: { _ in })
    }

    r.record("compiles", true)
}
