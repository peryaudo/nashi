// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_Style_percent(_ r: Recorder) {
    let value: NumberFormatter.Style = .percent
    _ = value
    r.record("compiled", true)
}
