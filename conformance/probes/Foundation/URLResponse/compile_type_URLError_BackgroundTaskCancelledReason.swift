// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_type_URLError_BackgroundTaskCancelledReason(_ r: Recorder) {
    let _: URLError.BackgroundTaskCancelledReason.Type = URLError.BackgroundTaskCancelledReason.self
    r.record("compiled", true)
}
