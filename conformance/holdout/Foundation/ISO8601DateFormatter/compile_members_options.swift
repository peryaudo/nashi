// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe compile_type_Options, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_members_options(_ r: Recorder) {
    let all: [ISO8601DateFormatter.Options] = [
        .withYear, .withMonth, .withWeekOfYear, .withDay, .withTime, .withTimeZone,
        .withSpaceBetweenDateAndTime, .withDashSeparatorInDate, .withColonSeparatorInTime,
        .withColonSeparatorInTimeZone, .withFullDate, .withFullTime, .withInternetDateTime,
        .withFractionalSeconds,
    ]
    let empty: ISO8601DateFormatter.Options = ISO8601DateFormatter.Options()
    let made: ISO8601DateFormatter.Options = ISO8601DateFormatter.Options(rawValue: all[0].rawValue)
    let raw: UInt = made.rawValue
    _ = (empty, raw)
    r.record("count", all.count)
}
