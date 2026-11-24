// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_into_matches(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 613917296.5)
    var first = Hasher()
    first.combine(date)
    var second = Hasher()
    date.hash(into: &second)
    r.record("sameAsCombine", first.finalize() == second.finalize())
    r.record("stableHashValue", date.hashValue == Date(timeIntervalSinceReferenceDate: 613917296.5).hashValue)
}
