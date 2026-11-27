// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.filter(_:) takes an escaping closure to Bool and returns Publishers.Filter over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_filter(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Filter<PassthroughSubject<Int, Oops>> = upstream.filter { x in x > 0 }
        _ = publisher
    }
    r.record("compiles", true)
}
