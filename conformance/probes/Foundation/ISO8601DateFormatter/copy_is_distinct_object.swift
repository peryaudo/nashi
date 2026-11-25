// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_copy_is_distinct_object(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let copy = f.copy() as? ISO8601DateFormatter
    r.record("isFormatter", copy != nil)
    r.record("sameObject", copy.map { $0 === f })
}
