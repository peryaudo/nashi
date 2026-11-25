// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_fraction_dropped_without_option(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("low", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400.25)))  // 2016-06-13T16:00:00.25Z
    r.record("high", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400.75)))  // 2016-06-13T16:00:00.75Z
}
