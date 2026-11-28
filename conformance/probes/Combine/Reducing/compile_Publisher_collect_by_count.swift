// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.collect(_:) takes an Int and returns Publishers.CollectByCount over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_collect_by_count(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.CollectByCount<PassthroughSubject<Int, Oops>> = upstream.collect(3)
        _ = publisher
    }
    r.record("compiles", true)
}
