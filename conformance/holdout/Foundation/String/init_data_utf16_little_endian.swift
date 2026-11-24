// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf16_little_endian(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("scalars", sco(String(data: Data([0x42, 0x30, 0x3D, 0xD8, 0x00, 0xDE]), encoding: .utf16LittleEndian)))
}
