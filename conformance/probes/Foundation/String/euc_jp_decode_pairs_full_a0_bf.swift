// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_euc_jp_decode_pairs_full_a0_bf(_ r: Recorder) {
    for lead in 160...191 {
        var row: [String] = []
        for trail in 0...255 {
            let s = String(data: Data([UInt8(lead), UInt8(trail)]), encoding: .japaneseEUC)
            row.append(s.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "+") } ?? "nil")
        }
        r.record("lead_" + String(lead, radix: 16), row)
    }
}
