// SPDX-License-Identifier: Apache-2.0
// Compile probe: catch whose closure returns a publisher with another failure type gives a publisher with that failure type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_catch_other_failure(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let caught: Publishers.Catch<PassthroughSubject<Int, Oops>, Fail<Int, Other>> = upstream.catch { _ in Fail<Int, Other>(error: .x) }
        let failure: Publishers.Catch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.Failure.Type = Other.self
        _ = (caught, failure)
    }
    _ = use
    r.record("compiles", true)
}
