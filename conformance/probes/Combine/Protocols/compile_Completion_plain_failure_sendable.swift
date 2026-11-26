// SPDX-License-Identifier: Apache-2.0
// Compile probe: a completion is Sendable whatever Error its Failure is.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Completion_plain_failure_sendable(_ r: Recorder) {
    struct Plain: Error {}
    func need<T: Sendable>(_: T.Type) {}
    need(Subscribers.Completion<Plain>.self)
    need(Subscribers.Completion<any Error>.self)
    r.record("compiles", true)
}
