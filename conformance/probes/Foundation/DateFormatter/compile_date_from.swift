// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_date_from(_ r: Recorder) {
    let method: (DateFormatter) -> (String) -> Date? = DateFormatter.date(from:)
    _ = method
    r.record("compiled", true)
}
