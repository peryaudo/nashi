// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_embedded_nul(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let source: [UInt8] = [0x61, 0x00, 0x62, 0x00]
    r.record("scalars", sco(String(bytes: source, encoding: .utf8)))
}
