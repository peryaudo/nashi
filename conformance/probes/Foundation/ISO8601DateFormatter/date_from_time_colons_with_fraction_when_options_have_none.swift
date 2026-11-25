// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_time_colons_with_fraction_when_options_have_none(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = [.withTime, .withFractionalSeconds]
    r.record("date", f.date(from: "16:00:00.250")?.timeIntervalSinceReferenceDate)
}
