// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeZone_set_nil(_ r: Recorder) {
    let f = DateFormatter()
    f.timeZone = TimeZone(identifier: "Pacific/Kiritimati")!
    f.timeZone = nil
    r.record("isNil", f.timeZone == nil)
    r.record("isKiritimati", f.timeZone?.identifier == "Pacific/Kiritimati")
    r.record("identifierEqualsCurrent", f.timeZone?.identifier == TimeZone.current.identifier)
}
