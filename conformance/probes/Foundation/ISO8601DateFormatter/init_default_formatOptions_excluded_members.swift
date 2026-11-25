// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_default_formatOptions_excluded_members(_ r: Recorder) {
    let options = ISO8601DateFormatter().formatOptions
    r.record("withFractionalSeconds", options.contains(.withFractionalSeconds))
    r.record("withSpaceBetweenDateAndTime", options.contains(.withSpaceBetweenDateAndTime))
    r.record("withWeekOfYear", options.contains(.withWeekOfYear))
}
