// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_latin1(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let source: [UInt8] = [0xA1, 0x4F, 0x6C, 0xE9]
    r.record("scalars", sco(String(bytes: source, encoding: .isoLatin1)))
}
