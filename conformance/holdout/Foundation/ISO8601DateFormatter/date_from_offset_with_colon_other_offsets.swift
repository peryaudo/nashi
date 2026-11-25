// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_offset_with_colon, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_offset_with_colon_other_offsets(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("zero", f.date(from: "2019-11-05T08:30:15+00:00")?.timeIntervalSinceReferenceDate)
    r.record("west", f.date(from: "2019-11-05T05:30:15-03:00")?.timeIntervalSinceReferenceDate)
}
