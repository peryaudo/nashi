// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_case_UnitsStyle_positional(_ r: Recorder) {
    let value: DateComponentsFormatter.UnitsStyle = DateComponentsFormatter.UnitsStyle.positional
    _ = value
    r.record("compiled", true)
}
