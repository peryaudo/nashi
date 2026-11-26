// SPDX-License-Identifier: Apache-2.0
// Compile probe: AnySubscriber.init(_:) takes a Subject whose output is the input and whose failure is the failure.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_AnySubscriber_init_subject(_ r: Recorder) {
    func erase<S: Subject>(_ subject: S) -> AnySubscriber<S.Output, S.Failure> {
        return AnySubscriber<S.Output, S.Failure>(subject)
    }
    r.record("compiles", true)
}
