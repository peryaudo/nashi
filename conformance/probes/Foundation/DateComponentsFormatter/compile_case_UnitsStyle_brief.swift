// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_case_UnitsStyle_brief(_ r: Recorder) {
    let value: DateComponentsFormatter.UnitsStyle = DateComponentsFormatter.UnitsStyle.brief
    _ = value
    r.record("compiled", true)
}
