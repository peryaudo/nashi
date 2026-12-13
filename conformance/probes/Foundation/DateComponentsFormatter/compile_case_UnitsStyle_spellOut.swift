// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_case_UnitsStyle_spellOut(_ r: Recorder) {
    let value: DateComponentsFormatter.UnitsStyle = DateComponentsFormatter.UnitsStyle.spellOut
    _ = value
    r.record("compiled", true)
}
