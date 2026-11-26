// SPDX-License-Identifier: Apache-2.0
// Compile probe: every Publisher has subscribe(_:) for a Subject of its output and failure, which returns an AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_Publisher_subscribe_subject(_ r: Recorder) {
    func attach<P: Publisher, S: Subject>(_ publisher: P, _ subject: S) -> AnyCancellable where S.Output == P.Output, S.Failure == P.Failure {
        let cancellable: AnyCancellable = publisher.subscribe(subject)
        return cancellable
    }
    r.record("compiles", true)
}
