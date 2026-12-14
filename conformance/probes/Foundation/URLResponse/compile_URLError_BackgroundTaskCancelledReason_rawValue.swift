// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_BackgroundTaskCancelledReason_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError.BackgroundTaskCancelledReason, Int> = \URLError.BackgroundTaskCancelledReason.rawValue
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
