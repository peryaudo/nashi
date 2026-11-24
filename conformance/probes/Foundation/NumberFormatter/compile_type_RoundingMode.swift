// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_type_RoundingMode(_ r: Recorder) {
    let type: NumberFormatter.RoundingMode.Type = NumberFormatter.RoundingMode.self
    _ = type
    r.record("compiled", true)
}
