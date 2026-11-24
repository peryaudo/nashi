// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_utf8(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let source: [UInt8] = [0x68, 0xC3, 0xA9]
    r.record("scalars", sco(String(bytes: source, encoding: .utf8)))
}
