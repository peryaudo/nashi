// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withInternetDateTime_parts(_ r: Recorder) {
    let whole = ISO8601DateFormatter.Options.withInternetDateTime
    let listed: ISO8601DateFormatter.Options = [.withFullDate, .withFullTime, .withDashSeparatorInDate, .withColonSeparatorInTime, .withColonSeparatorInTimeZone]
    r.record("equalsListed", whole == listed)
    r.record("withFullDate", whole.contains(.withFullDate))
    r.record("withFullTime", whole.contains(.withFullTime))
    r.record("withDashSeparatorInDate", whole.contains(.withDashSeparatorInDate))
    r.record("withColonSeparatorInTime", whole.contains(.withColonSeparatorInTime))
    r.record("withColonSeparatorInTimeZone", whole.contains(.withColonSeparatorInTimeZone))
    r.record("withTimeZone", whole.contains(.withTimeZone))
    r.record("withTime", whole.contains(.withTime))
    r.record("withSpaceBetweenDateAndTime", whole.contains(.withSpaceBetweenDateAndTime))
    r.record("withFractionalSeconds", whole.contains(.withFractionalSeconds))
    r.record("withWeekOfYear", whole.contains(.withWeekOfYear))
}
