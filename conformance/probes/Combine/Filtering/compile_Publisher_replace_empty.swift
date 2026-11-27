// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.replaceEmpty(with:) takes an element of the output type and returns Publishers.ReplaceEmpty over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_replace_empty(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.ReplaceEmpty<PassthroughSubject<Int, Oops>> = upstream.replaceEmpty(with: 0)
        _ = publisher
    }
    r.record("compiles", true)
}
