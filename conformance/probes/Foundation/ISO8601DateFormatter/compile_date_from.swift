// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_date_from(_ r: Recorder) {
    let method: (ISO8601DateFormatter) -> (String) -> Date? = ISO8601DateFormatter.date(from:)
    _ = method
    r.record("compiled", true)
}
