// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryMin(by:) returns Publishers.TryComparison over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_try_min(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryComparison<PassthroughSubject<Int, Oops>> = upstream.tryMin(by: { a, b in if a < 0 { throw Oops.boom }; return a < b })
        _ = publisher
    }
    r.record("compiles", true)
}
