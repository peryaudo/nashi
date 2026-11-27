// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.ignoreOutput() returns Publishers.IgnoreOutput over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_ignore_output(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>> = upstream.ignoreOutput()
        _ = publisher
    }
    r.record("compiles", true)
}
