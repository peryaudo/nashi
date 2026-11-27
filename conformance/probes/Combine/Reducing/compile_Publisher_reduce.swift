// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.reduce(_:_:) takes an initial result of any type and an escaping closure of the result and an element, and returns Publishers.Reduce over the receiver and that type.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Reduce<PassthroughSubject<Int, Oops>, String> = upstream.reduce("") { acc, x in acc + "\(x)" }
        _ = publisher
    }
    func generic<P: Publisher, T>(_ upstream: P, _ initial: T, _ next: @escaping (T, P.Output) -> T) -> Publishers.Reduce<P, T> { upstream.reduce(initial, next) }
    r.record("compiles", true)
}
