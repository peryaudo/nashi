// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.max(by:) returns Publishers.Comparison over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_max_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Comparison<PassthroughSubject<Int, Oops>> = upstream.max(by: { a, b in a < b })
        _ = publisher
    }
    r.record("compiles", true)
}
