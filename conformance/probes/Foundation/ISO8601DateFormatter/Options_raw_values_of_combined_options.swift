// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_raw_values_of_combined_options(_ r: Recorder) {
    r.record("withFullDate", ISO8601DateFormatter.Options.withFullDate.rawValue)
    r.record("withFullTime", ISO8601DateFormatter.Options.withFullTime.rawValue)
    r.record("withInternetDateTime", ISO8601DateFormatter.Options.withInternetDateTime.rawValue)
}
