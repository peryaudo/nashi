// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QualityOfService_utility(_ r: Recorder) {
    let value: QualityOfService = QualityOfService.utility
    _ = value
    r.record("compiled", true)
}
