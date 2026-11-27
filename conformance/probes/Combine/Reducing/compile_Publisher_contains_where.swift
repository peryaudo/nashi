// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.contains(where:) returns Publishers.ContainsWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.ContainsWhere<PassthroughSubject<Int, Oops>> = upstream.contains(where: { x in x > 0 })
        _ = publisher
    }
    r.record("compiles", true)
}
