// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.count() returns Publishers.Count over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_count(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Count<PassthroughSubject<Int, Oops>> = upstream.count()
        _ = publisher
    }
    r.record("compiles", true)
}
