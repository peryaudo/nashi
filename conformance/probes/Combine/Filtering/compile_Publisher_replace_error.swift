// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.replaceError(with:) takes an element of the output type and returns Publishers.ReplaceError over the receiver.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Publisher_replace_error(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.ReplaceError<PassthroughSubject<Int, Oops>> = upstream.replaceError(with: 0)
        _ = publisher
    }
    r.record("compiles", true)
}
