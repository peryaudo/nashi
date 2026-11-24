// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_MatchingPolicy_hash_set_dedup(_ r: Recorder) {
    let values: [Calendar.MatchingPolicy] = [.nextTime, .nextTimePreservingSmallerComponents, .previousTimePreservingSmallerComponents, .strict, .nextTime]
    r.record("count", Set(values).count)
    r.record("firstEqualsLast", values.first == values.last)
}
