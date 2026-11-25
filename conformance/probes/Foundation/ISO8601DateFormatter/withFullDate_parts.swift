// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFullDate_parts(_ r: Recorder) {
    let whole = ISO8601DateFormatter.Options.withFullDate
    let listed: ISO8601DateFormatter.Options = [.withYear, .withMonth, .withDay]
    r.record("equalsListed", whole == listed)
    r.record("withYear", whole.contains(.withYear))
    r.record("withMonth", whole.contains(.withMonth))
    r.record("withDay", whole.contains(.withDay))
    r.record("withWeekOfYear", whole.contains(.withWeekOfYear))
    r.record("withDashSeparatorInDate", whole.contains(.withDashSeparatorInDate))
}
