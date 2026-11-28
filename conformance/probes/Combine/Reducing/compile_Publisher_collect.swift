// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.collect() returns Publishers.Collect over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_collect(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Collect<PassthroughSubject<Int, Oops>> = upstream.collect()
        _ = publisher
    }
    r.record("compiles", true)
}
