// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_windows_1252_encode_scalars_0000_02ff(_ r: Recorder) {
    var out: [String] = []
    for v in 0...0x2FF {
        guard let u = Unicode.Scalar(UInt32(v)) else { continue }
        if let d = String(Character(u)).data(using: .windowsCP1252) {
            out.append(String(v, radix: 16) + ":" + d.map { String($0, radix: 16) }.joined(separator: " "))
        }
    }
    r.record("encodable", out)
}
