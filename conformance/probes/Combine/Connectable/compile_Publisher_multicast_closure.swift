// SPDX-License-Identifier: Apache-2.0
// Compile probe: multicast(_:) takes an unlabelled escaping closure that makes a subject of the publisher's output and failure and returns Publishers.Multicast<Self, S>.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Publisher_multicast_closure(_ r: Recorder) {
    func call<P: Publisher>(_ publisher: P) -> Publishers.Multicast<P, PassthroughSubject<P.Output, P.Failure>> {
        return publisher.multicast { PassthroughSubject<P.Output, P.Failure>() }
    }
    func generic<P: Publisher, S: Subject>(_ publisher: P, _ make: @escaping () -> S) -> Publishers.Multicast<P, S> where S.Output == P.Output, S.Failure == P.Failure {
        return publisher.multicast(make)
    }
    r.record("compiles", true)
}
