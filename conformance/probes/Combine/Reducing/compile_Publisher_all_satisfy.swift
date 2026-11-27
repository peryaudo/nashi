// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.allSatisfy(_:) takes an escaping closure of an element to Bool and returns Publishers.AllSatisfy over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_all_satisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.AllSatisfy<PassthroughSubject<Int, Oops>> = upstream.allSatisfy { $0 > 3 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) -> Bool) -> Publishers.AllSatisfy<P> { upstream.allSatisfy(predicate) }
    r.record("compiles", true)
}
