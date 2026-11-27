// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryAllSatisfy(_:) takes an escaping closure of an element to Bool that can throw and returns Publishers.TryAllSatisfy over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_try_all_satisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryAllSatisfy<PassthroughSubject<Int, Oops>> = upstream.tryAllSatisfy { x in if x < 0 { throw Oops.boom }; return x > 3 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) throws -> Bool) -> Publishers.TryAllSatisfy<P> { upstream.tryAllSatisfy(predicate) }
    r.record("compiles", true)
}
