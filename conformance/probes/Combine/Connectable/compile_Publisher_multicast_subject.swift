// SPDX-License-Identifier: Apache-2.0
// Compile probe: multicast(subject:) takes a subject of the publisher's output and failure and returns Publishers.Multicast<Self, S>.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Publisher_multicast_subject(_ r: Recorder) {
    func call<P: Publisher, S: Subject>(_ publisher: P, _ subject: S) -> Publishers.Multicast<P, S> where S.Output == P.Output, S.Failure == P.Failure {
        return publisher.multicast(subject: subject)
    }
    let method: (Just<Int>) -> (PassthroughSubject<Int, Never>) -> Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>> = Just<Int>.multicast(subject:)
    _ = method
    r.record("compiles", true)
}
