// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_RepeatedTimePolicy_encode_decode_round_trip(_ r: Recorder) {
    let values: [Calendar.RepeatedTimePolicy] = [.first, .last]
    var same: Bool? = nil
    do {
        let data = try JSONEncoder().encode(values)
        same = try JSONDecoder().decode([Calendar.RepeatedTimePolicy].self, from: data) == values
    } catch {
        same = nil
    }
    r.record("same", same)
}
