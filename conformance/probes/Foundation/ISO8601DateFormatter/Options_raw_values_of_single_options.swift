// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_raw_values_of_single_options(_ r: Recorder) {
    r.record("withYear", ISO8601DateFormatter.Options.withYear.rawValue)
    r.record("withMonth", ISO8601DateFormatter.Options.withMonth.rawValue)
    r.record("withWeekOfYear", ISO8601DateFormatter.Options.withWeekOfYear.rawValue)
    r.record("withDay", ISO8601DateFormatter.Options.withDay.rawValue)
    r.record("withTime", ISO8601DateFormatter.Options.withTime.rawValue)
    r.record("withTimeZone", ISO8601DateFormatter.Options.withTimeZone.rawValue)
    r.record("withSpaceBetweenDateAndTime", ISO8601DateFormatter.Options.withSpaceBetweenDateAndTime.rawValue)
    r.record("withDashSeparatorInDate", ISO8601DateFormatter.Options.withDashSeparatorInDate.rawValue)
    r.record("withColonSeparatorInTime", ISO8601DateFormatter.Options.withColonSeparatorInTime.rawValue)
    r.record("withColonSeparatorInTimeZone", ISO8601DateFormatter.Options.withColonSeparatorInTimeZone.rawValue)
    r.record("withFractionalSeconds", ISO8601DateFormatter.Options.withFractionalSeconds.rawValue)
}
