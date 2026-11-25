// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe string_from_before_gregorian_cutover, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_before_gregorian_cutover_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: -25260638400)))  // 1200-07-10T12:00:00Z
}
