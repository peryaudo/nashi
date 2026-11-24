// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_encode_decode_round_trip(_ r: Recorder) {
    let ids: [Calendar.Identifier] = [.gregorian, .ethiopicAmeteAlem, .persian, .indian, .coptic]
    var same: Bool? = nil
    do {
        let data = try JSONEncoder().encode(ids)
        same = try JSONDecoder().decode([Calendar.Identifier].self, from: data) == ids
    } catch {
        same = nil
    }
    r.record("same", same)
}
