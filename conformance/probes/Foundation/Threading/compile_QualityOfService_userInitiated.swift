// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QualityOfService_userInitiated(_ r: Recorder) {
    let value: QualityOfService = QualityOfService.userInitiated
    _ = value
    r.record("compiled", true)
}
