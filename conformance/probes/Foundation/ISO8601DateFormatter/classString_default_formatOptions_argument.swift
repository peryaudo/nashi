// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_classString_default_formatOptions_argument(_ r: Recorder) {
    let zone = TimeZone(identifier: "GMT")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    r.record("omitted", ISO8601DateFormatter.string(from: date, timeZone: zone))
    r.record("explicitEmpty", ISO8601DateFormatter.string(from: date, timeZone: zone, formatOptions: []))
}
