// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_BackgroundTaskCancelledReason_init_labels_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: (Int) -> URLError.BackgroundTaskCancelledReason? = URLError.BackgroundTaskCancelledReason.init(rawValue:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
