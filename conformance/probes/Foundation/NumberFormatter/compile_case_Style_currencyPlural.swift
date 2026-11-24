// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_Style_currencyPlural(_ r: Recorder) {
    let value: NumberFormatter.Style = .currencyPlural
    _ = value
    r.record("compiled", true)
}
