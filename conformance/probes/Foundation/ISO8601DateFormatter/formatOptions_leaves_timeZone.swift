// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_leaves_timeZone(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
    r.record("zone", f.timeZone?.identifier)
}
