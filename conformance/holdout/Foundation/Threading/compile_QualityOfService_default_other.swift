// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QualityOfService_default_other(_ r: Recorder) {
    let value: QualityOfService = .default
    _ = value
    r.record("compiled", true)
}
