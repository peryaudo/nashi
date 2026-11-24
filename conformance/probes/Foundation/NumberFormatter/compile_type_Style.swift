// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_type_Style(_ r: Recorder) {
    let type: NumberFormatter.Style.Type = NumberFormatter.Style.self
    _ = type
    r.record("compiled", true)
}
