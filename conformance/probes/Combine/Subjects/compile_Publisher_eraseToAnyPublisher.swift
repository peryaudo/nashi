// SPDX-License-Identifier: Apache-2.0
// Compile probe: every Publisher has eraseToAnyPublisher(), which returns an AnyPublisher of its output and failure.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_Publisher_eraseToAnyPublisher(_ r: Recorder) {
    func erase<P: Publisher>(_ publisher: P) -> AnyPublisher<P.Output, P.Failure> {
        let member: () -> AnyPublisher<P.Output, P.Failure> = publisher.eraseToAnyPublisher
        return member()
    }
    r.record("compiles", true)
}
