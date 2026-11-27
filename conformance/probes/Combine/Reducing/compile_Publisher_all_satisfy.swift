// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.allSatisfy(_:) returns Publishers.AllSatisfy over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_all_satisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.AllSatisfy<PassthroughSubject<Int, Oops>> = upstream.allSatisfy({ x in x > 0 })
        _ = publisher
    }
    r.record("compiles", true)
}
