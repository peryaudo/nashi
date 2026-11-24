// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_case_Style_long(_ r: Recorder) {
    let value: DateFormatter.Style = DateFormatter.Style.long
    _ = value
    r.record("compiled", true)
}
