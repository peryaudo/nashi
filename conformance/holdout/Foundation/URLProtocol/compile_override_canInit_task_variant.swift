// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private class AlternateTaskAdmissionProtocol: URLProtocol {
    override class func canInit(with task: URLSessionTask) -> Bool {
        true
    }
}

private final class FurtherTaskAdmissionProtocol: AlternateTaskAdmissionProtocol {}

func probe_Foundation_URLProtocol_compile_override_canInit_task_variant(_ r: Recorder) {
    let _: URLProtocol.Type = FurtherTaskAdmissionProtocol.self
    r.record("compiled", true)
}
