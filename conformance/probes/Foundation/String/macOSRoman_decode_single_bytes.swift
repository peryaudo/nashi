// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_macOSRoman_decode_single_bytes(_ r: Recorder) {
    var out: [String] = []
    for b in 0...0xFF {
        let s = String(data: Data([UInt8(b)]), encoding: .macOSRoman)
        out.append(String(b, radix: 16) + ":" + (s.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "+") } ?? "nil"))
    }
    r.record("decoded", out)
}
