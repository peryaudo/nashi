// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_case_Style_full(_ r: Recorder) {
    let value: DateFormatter.Style = DateFormatter.Style.full
    _ = value
    r.record("compiled", true)
}
