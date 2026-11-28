// SPDX-License-Identifier: Apache-2.0
// Compile probe: catch whose closure returns a Just gives a publisher whose failure is Never, so sink(receiveValue:) builds on it.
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
        let caught = upstream.catch { _ in Just(0) }
        let failure: Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>>.Failure.Type = Never.self
        _ = failure
        return caught.sink(receiveValue: { _ in })
    }
    _ = use
    r.record("compiles", true)
}
