// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_BackgroundTaskCancelledReason_backgroundUpdatesDisabled(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.BackgroundTaskCancelledReason = URLError.BackgroundTaskCancelledReason.backgroundUpdatesDisabled
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
