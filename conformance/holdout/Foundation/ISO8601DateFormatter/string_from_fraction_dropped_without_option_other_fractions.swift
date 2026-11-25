// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_fraction_dropped_without_option, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_fraction_dropped_without_option_other_fractions(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("low", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415.125)))  // 2019-11-05T08:30:15.125Z
    r.record("high", f.string(from: Date(timeIntervalSinceReferenceDate: 594635415.875)))  // 2019-11-05T08:30:15.875Z
}
