// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_dateFormatFromTemplate(_ r: Recorder) {
    let method: (String, Int, Locale?) -> String? = DateFormatter.dateFormat(fromTemplate:options:locale:)
    _ = method
    r.record("compiled", true)
}
