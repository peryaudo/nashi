// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_hash_set_dedup(_ r: Recorder) {
    let ids: [Calendar.Identifier] = [.gregorian, .iso8601, .gregorian, .hebrew, .iso8601]
    r.record("count", Set(ids).count)
    r.record("hashEqual", Calendar.Identifier.gregorian.hashValue == Calendar.Identifier.gregorian.hashValue)
}
