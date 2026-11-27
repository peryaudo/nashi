// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryReduce(_:_:) takes an initial result of any type and an escaping closure that can throw, and returns Publishers.TryReduce over the receiver and that type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_try_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryReduce<PassthroughSubject<Int, Oops>, String> = upstream.tryReduce("") { acc, x in if x < 0 { throw Oops.boom }; return acc + "\(x)" }
        _ = publisher
    }
    func generic<P: Publisher, T>(_ upstream: P, _ initial: T, _ next: @escaping (T, P.Output) throws -> T) -> Publishers.TryReduce<P, T> { upstream.tryReduce(initial, next) }
    r.record("compiles", true)
}
