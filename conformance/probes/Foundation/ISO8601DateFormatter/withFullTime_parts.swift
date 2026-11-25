// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_withFullTime_parts(_ r: Recorder) {
    let whole = ISO8601DateFormatter.Options.withFullTime
    let listed: ISO8601DateFormatter.Options = [.withTime, .withTimeZone, .withColonSeparatorInTime, .withColonSeparatorInTimeZone]
    r.record("equalsListed", whole == listed)
    r.record("withTime", whole.contains(.withTime))
    r.record("withTimeZone", whole.contains(.withTimeZone))
    r.record("withColonSeparatorInTime", whole.contains(.withColonSeparatorInTime))
    r.record("withColonSeparatorInTimeZone", whole.contains(.withColonSeparatorInTimeZone))
    r.record("withFractionalSeconds", whole.contains(.withFractionalSeconds))
}
