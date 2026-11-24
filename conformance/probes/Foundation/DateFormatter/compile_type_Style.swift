// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_type_Style(_ r: Recorder) {
    let type: DateFormatter.Style.Type = DateFormatter.Style.self
    _ = type
    r.record("compiled", true)
}
