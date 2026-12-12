// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_shift_jis_decode_pairs_full_80_9f(_ r: Recorder) {
    for lead in 128...159 {
        var row: [String] = []
        for trail in 0...255 {
            let s = String(data: Data([UInt8(lead), UInt8(trail)]), encoding: .shiftJIS)
            row.append(s.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "+") } ?? "nil")
        }
        r.record("lead_" + String(lead, radix: 16), row)
    }
}
