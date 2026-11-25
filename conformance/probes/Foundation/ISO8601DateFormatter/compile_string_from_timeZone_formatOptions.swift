// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_string_from_timeZone_formatOptions(_ r: Recorder) {
    let method: (Date, TimeZone, ISO8601DateFormatter.Options) -> String = ISO8601DateFormatter.string(from:timeZone:formatOptions:)
    let defaulted: (Date, TimeZone) -> String = { ISO8601DateFormatter.string(from: $0, timeZone: $1) }
    _ = (method, defaulted)
    r.record("compiled", true)
}
