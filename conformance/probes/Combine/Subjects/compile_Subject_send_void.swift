// SPDX-License-Identifier: Apache-2.0
// Compile probe: a Subject whose output is Void has send() without arguments.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_Subject_send_void(_ r: Recorder) {
    func member<S: Subject>(_ subject: S) -> () -> Void where S.Output == Void {
        return { subject.send() }
    }
    r.record("compiles", true)
}
