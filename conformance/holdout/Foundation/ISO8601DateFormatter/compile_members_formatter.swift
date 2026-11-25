// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe compile_class_ISO8601DateFormatter, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_members_formatter(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    let zone: TimeZone? = f.timeZone
    let options: ISO8601DateFormatter.Options = f.formatOptions
    let format: (Date) -> String = f.string(from:)
    let parse: (String) -> Date? = f.date(from:)
    let once: (Date, TimeZone, ISO8601DateFormatter.Options) -> String = { ISO8601DateFormatter.string(from: $0, timeZone: $1, formatOptions: $2) }
    let base: Formatter = f
    let copying: any NSCopying = f
    let coding: any NSSecureCoding = f
    _ = (zone, options, format, parse, once, base, copying, coding)
    r.record("compiled", true)
}
