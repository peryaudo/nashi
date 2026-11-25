// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_single_options_are_distinct_bits(_ r: Recorder) {
    let singles: [ISO8601DateFormatter.Options] = [
        .withYear, .withMonth, .withWeekOfYear, .withDay, .withTime, .withTimeZone,
        .withSpaceBetweenDateAndTime, .withDashSeparatorInDate, .withColonSeparatorInTime,
        .withColonSeparatorInTimeZone, .withFractionalSeconds,
    ]
    var union: ISO8601DateFormatter.Options = []
    var overlaps = 0
    for option in singles {
        if !union.isDisjoint(with: option) { overlaps += 1 }
        union.formUnion(option)
    }
    r.record("overlaps", overlaps)
    r.record("bitCounts", singles.map { $0.rawValue.nonzeroBitCount })
}
