// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_enum_QualityOfService(_ r: Recorder) {
    let type: QualityOfService.Type = QualityOfService.self
    _ = type
    r.record("compiled", true)
}
