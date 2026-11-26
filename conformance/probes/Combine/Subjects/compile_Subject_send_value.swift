// SPDX-License-Identifier: Apache-2.0
// Compile probe: send(_:) of Subject takes the output and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_Subject_send_value(_ r: Recorder) {
    func member<S: Subject>(_ subject: S) -> (S.Output) -> Void {
        let send: (S.Output) -> Void = subject.send(_:)
        return send
    }
    r.record("compiles", true)
}
