// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_qualityOfService_other(_ r: Recorder) {
    let thread = Thread()
    thread.qualityOfService = .utility
    let service: QualityOfService = thread.qualityOfService
    _ = service
    r.record("compiled", true)
}
