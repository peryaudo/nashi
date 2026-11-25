// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_second_year_before_year_one(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    // 400 days before Date.distantPast (-63114076800): in the second year before year 1.
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: -63148636800)))
}
