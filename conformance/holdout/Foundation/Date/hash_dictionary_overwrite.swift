// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_dictionary_overwrite(_ r: Recorder) {
    var counts: [Date: Int] = [:]
    counts[Date(timeIntervalSinceReferenceDate: 100)] = 1
    counts[Date(timeIntervalSinceReferenceDate: 40).addingTimeInterval(60)] = 2
    counts[Date(timeIntervalSinceReferenceDate: 101)] = 3
    r.record("count", counts.count)
    r.record("overwritten", counts[Date(timeIntervalSinceReferenceDate: 100)])
    var hasher = Hasher()
    Date(timeIntervalSinceReferenceDate: 100).hash(into: &hasher)
    var other = Hasher()
    other.combine(Date(timeIntervalSinceReferenceDate: 100))
    r.record("sameAsCombine", hasher.finalize() == other.finalize())
}
