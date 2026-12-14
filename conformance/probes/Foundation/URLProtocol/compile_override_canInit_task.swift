// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class TaskAdmissionProtocol: URLProtocol {
    override class func canInit(with task: URLSessionTask) -> Bool {
        false
    }
}

func probe_Foundation_URLProtocol_compile_override_canInit_task(_ r: Recorder) {
    let _: URLProtocol.Type = TaskAdmissionProtocol.self
    r.record("compiled", true)
}
