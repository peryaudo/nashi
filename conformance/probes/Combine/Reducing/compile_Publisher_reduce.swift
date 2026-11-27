// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.reduce(_:_:) returns Publishers.Reduce over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Reduce<PassthroughSubject<Int, Oops>, Int> = upstream.reduce(0, { a, x in a + x })
        _ = publisher
    }
    r.record("compiles", true)
}
