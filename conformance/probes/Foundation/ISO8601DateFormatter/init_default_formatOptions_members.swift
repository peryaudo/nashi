// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_default_formatOptions_members(_ r: Recorder) {
    let options = ISO8601DateFormatter().formatOptions
    r.record("withInternetDateTime", options.contains(.withInternetDateTime))
    r.record("withDashSeparatorInDate", options.contains(.withDashSeparatorInDate))
    r.record("withColonSeparatorInTime", options.contains(.withColonSeparatorInTime))
    r.record("withTimeZone", options.contains(.withTimeZone))
}
