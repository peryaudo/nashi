// SPDX-License-Identifier: Apache-2.0
// Compile probe: send(completion:) of Subject takes a completion of the failure type and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_Subject_send_completion(_ r: Recorder) {
    func member<S: Subject>(_ subject: S) -> (Subscribers.Completion<S.Failure>) -> Void {
        let send: (Subscribers.Completion<S.Failure>) -> Void = subject.send(completion:)
        return send
    }
    r.record("compiles", true)
}
