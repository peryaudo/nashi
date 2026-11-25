// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_default_formatOptions_equals_documented_list(_ r: Recorder) {
    let options = ISO8601DateFormatter().formatOptions
    let listed: ISO8601DateFormatter.Options = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime, .withTimeZone]
    r.record("equalsListed", options == listed)
    r.record("equalsInternetDateTimeAlone", options == .withInternetDateTime)
    r.record("rawValue", options.rawValue)
}
