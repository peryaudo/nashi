// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_case_UnitsStyle_short(_ r: Recorder) {
    let value: DateComponentsFormatter.UnitsStyle = DateComponentsFormatter.UnitsStyle.short
    _ = value
    r.record("compiled", true)
}
