// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryContains(where:) returns Publishers.TryContainsWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_try_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>> = upstream.tryContains(where: { x in if x < 0 { throw Oops.boom }; return x > 0 })
        _ = publisher
    }
    r.record("compiles", true)
}
