// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_then_insert_builds_default(_ r: Recorder) {
    var options = ISO8601DateFormatter.Options()
    options.insert(.withInternetDateTime)
    options.insert(.withDashSeparatorInDate)
    options.insert(.withColonSeparatorInTime)
    options.insert(.withTimeZone)
    r.record("equalsFormatterDefault", options == ISO8601DateFormatter().formatOptions)
}
