// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.removeDuplicates(by:) takes an escaping closure of two elements to Bool, with no constraint on the output, and returns Publishers.RemoveDuplicates over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_remove_duplicates_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    struct Plain { let n: Int }
    func use(_ upstream: PassthroughSubject<Plain, Oops>) {
        let publisher: Publishers.RemoveDuplicates<PassthroughSubject<Plain, Oops>> = upstream.removeDuplicates(by: { a, b in a.n == b.n })
        _ = publisher
    }
    r.record("compiles", true)
}
