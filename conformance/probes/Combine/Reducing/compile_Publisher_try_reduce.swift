// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryReduce(_:_:) takes an initial value and an escaping closure that can throw, and returns Publishers.TryReduce over the receiver with the type of the value.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_try_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryReduce<PassthroughSubject<Int, Oops>, String> = upstream.tryReduce("") { a, x in if x < 0 { throw Oops.boom }; return a + String(x) }
        _ = publisher
    }
    r.record("compiles", true)
}
