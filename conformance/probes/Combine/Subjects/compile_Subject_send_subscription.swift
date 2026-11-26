// SPDX-License-Identifier: Apache-2.0
// Compile probe: send(subscription:) of Subject takes any Subscription and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_Subject_send_subscription(_ r: Recorder) {
    func member<S: Subject>(_ subject: S) -> (any Subscription) -> Void {
        let send: (any Subscription) -> Void = subject.send(subscription:)
        return send
    }
    r.record("compiles", true)
}
