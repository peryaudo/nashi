// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_Style_decimal(_ r: Recorder) {
    let value: NumberFormatter.Style = .decimal
    _ = value
    r.record("compiled", true)
}
