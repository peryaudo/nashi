// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_euc_jp_decode_code_set_3_lead_d0_fe(_ r: Recorder) {
    for lead in 0xD0...0xFE {
        var row: [String] = []
        for trail in 0xA1...0xFE {
            let s = String(data: Data([0x8F, UInt8(lead), UInt8(trail)]), encoding: .japaneseEUC)
            row.append(s.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "+") } ?? "nil")
        }
        r.record("lead_" + String(lead, radix: 16), row)
    }
}
