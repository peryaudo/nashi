// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_MatchingPolicy_encode_decode_round_trip(_ r: Recorder) {
    let values: [Calendar.MatchingPolicy] = [.nextTime, .nextTimePreservingSmallerComponents, .previousTimePreservingSmallerComponents, .strict]
    var same: Bool? = nil
    do {
        let data = try JSONEncoder().encode(values)
        same = try JSONDecoder().decode([Calendar.MatchingPolicy].self, from: data) == values
    } catch {
        same = nil
    }
    r.record("same", same)
}
