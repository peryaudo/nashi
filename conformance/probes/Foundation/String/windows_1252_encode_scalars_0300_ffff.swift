// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_windows_1252_encode_scalars_0300_ffff(_ r: Recorder) {
    var out: [String] = []
    for v in 0x300...0xFFFF {
        guard let u = Unicode.Scalar(UInt32(v)) else { continue }
        if let d = String(Character(u)).data(using: .windowsCP1252) {
            out.append(String(v, radix: 16) + ":" + d.map { String($0, radix: 16) }.joined(separator: " "))
        }
    }
    r.record("encodable", out)
}
