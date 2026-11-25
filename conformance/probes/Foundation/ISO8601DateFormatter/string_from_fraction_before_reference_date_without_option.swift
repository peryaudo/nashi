// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_fraction_before_reference_date_without_option(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("low", f.string(from: Date(timeIntervalSinceReferenceDate: -86399.75)))
    r.record("high", f.string(from: Date(timeIntervalSinceReferenceDate: -86399.25)))
}
