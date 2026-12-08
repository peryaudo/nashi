// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_shift_jis_decode_pairs_lead_e0_fc(_ r: Recorder) {
    for lead in 0xE0...0xFC {
        var row: [String] = []
        for trail in 0x40...0xFC {
            let s = String(data: Data([ UInt8(lead), UInt8(trail)]), encoding: .shiftJIS)
            row.append(s.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "+") } ?? "nil")
        }
        r.record("lead_" + String(lead, radix: 16), row)
    }
}
