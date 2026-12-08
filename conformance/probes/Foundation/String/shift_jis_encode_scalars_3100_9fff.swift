// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_shift_jis_encode_scalars_3100_9fff(_ r: Recorder) {
    var out: [String] = []
    for v in 0x3100...0x9FFF {
        guard let u = Unicode.Scalar(UInt32(v)) else { continue }
        if let d = String(Character(u)).data(using: .shiftJIS) {
            out.append(String(v, radix: 16) + ":" + d.map { String($0, radix: 16) }.joined(separator: " "))
        }
    }
    r.record("encodable", out)
}
