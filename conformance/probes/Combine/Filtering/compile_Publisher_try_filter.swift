// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryFilter(_:) takes an escaping closure to Bool that can throw and returns Publishers.TryFilter over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_try_filter(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryFilter<PassthroughSubject<Int, Oops>> = upstream.tryFilter { x in if x < 0 { throw Oops.boom }; return x > 0 }
        _ = publisher
    }
    r.record("compiles", true)
}
