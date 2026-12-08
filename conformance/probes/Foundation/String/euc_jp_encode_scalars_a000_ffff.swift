// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_euc_jp_encode_scalars_a000_ffff(_ r: Recorder) {
    var out: [String] = []
    for v in 0xA000...0xFFFF {
        guard let u = Unicode.Scalar(UInt32(v)) else { continue }
        if let d = String(Character(u)).data(using: .japaneseEUC) {
            out.append(String(v, radix: 16) + ":" + d.map { String($0, radix: 16) }.joined(separator: " "))
        }
    }
    r.record("encodable", out)
}
