// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_set_dedup(_ r: Recorder) {
    let dates: Set = [
        Date(timeIntervalSinceReferenceDate: 5),
        Date(timeIntervalSince1970: 978307205),
        Date(timeIntervalSinceReferenceDate: 5),
        Date(timeIntervalSinceReferenceDate: 6),
    ]
    r.record("count", dates.count)
    r.record("containsRelative", dates.contains(Date(timeInterval: 1, since: Date(timeIntervalSinceReferenceDate: 5))))
}
