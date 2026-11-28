// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.dropFirst(_:) takes an Int with a default and returns Publishers.Drop over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_drop_first(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Drop<PassthroughSubject<Int, Oops>> = upstream.dropFirst(3)
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ count: Int) -> (Publishers.Drop<P>, Publishers.Drop<P>) { (upstream.dropFirst(count), upstream.dropFirst()) }
    r.record("compiles", true)
}
