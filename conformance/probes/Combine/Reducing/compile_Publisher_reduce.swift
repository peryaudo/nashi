// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.reduce(_:_:) takes an initial value and an escaping closure of the accumulated value and an element, and returns Publishers.Reduce over the receiver with the type of the value.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Reduce<PassthroughSubject<Int, Oops>, String> = upstream.reduce("") { a, x in a + String(x) }
        _ = publisher
    }
    r.record("compiles", true)
}
