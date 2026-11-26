// SPDX-License-Identifier: Apache-2.0
// Compile probe: AnyPublisher.init(_:) takes a publisher of the same output and failure.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_AnyPublisher_init(_ r: Recorder) {
    func wrap<P: Publisher>(_ publisher: P) -> AnyPublisher<P.Output, P.Failure> {
        return AnyPublisher<P.Output, P.Failure>(publisher)
    }
    r.record("compiles", true)
}
