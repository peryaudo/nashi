// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryRemoveDuplicates(by:) takes an escaping closure of two elements to Bool that can throw and returns Publishers.TryRemoveDuplicates over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_try_remove_duplicates(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>> = upstream.tryRemoveDuplicates(by: { a, b in if a < 0 { throw Oops.boom }; return a == b })
        _ = publisher
    }
    r.record("compiles", true)
}
