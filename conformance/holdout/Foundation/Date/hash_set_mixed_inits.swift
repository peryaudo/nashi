// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_set_mixed_inits(_ r: Recorder) {
    let dates: Set = [
        Date(timeIntervalSince1970: 0),
        Date(timeIntervalSinceReferenceDate: -978307200),
        Date(timeIntervalSinceReferenceDate: -0.0),
        Date(timeIntervalSinceReferenceDate: 0.0),
        Date(timeInterval: -978307200, since: Date(timeIntervalSinceReferenceDate: 0)),
    ]
    r.record("count", dates.count)
    r.record("containsEpoch", dates.contains(Date(timeIntervalSince1970: 0)))
    r.record("sameHash", Date(timeIntervalSince1970: 0).hashValue == Date(timeIntervalSinceReferenceDate: -978307200).hashValue)
}
