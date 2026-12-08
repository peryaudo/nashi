// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_shift_jis_decode_pairs_lead_81_9f(_ r: Recorder) {
    for lead in 0x81...0x9F {
        var row: [String] = []
        for trail in 0x40...0xFC {
            let s = String(data: Data([ UInt8(lead), UInt8(trail)]), encoding: .shiftJIS)
            row.append(s.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "+") } ?? "nil")
        }
        r.record("lead_" + String(lead, radix: 16), row)
    }
}
