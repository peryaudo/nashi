// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe date_from_lowercase_designators, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_lowercase_designators_other_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    r.record("t", f.date(from: "2019-11-05t08:30:15Z")?.timeIntervalSinceReferenceDate)
    r.record("z", f.date(from: "2019-11-05T08:30:15z")?.timeIntervalSinceReferenceDate)
}
