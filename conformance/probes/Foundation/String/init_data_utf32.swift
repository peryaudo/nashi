// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf32(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("bigEndian", sco(String(data: Data([0x00, 0x01, 0xF6, 0x00]), encoding: .utf32BigEndian)))
    r.record("littleEndian", sco(String(data: Data([0x00, 0xF6, 0x01, 0x00]), encoding: .utf32LittleEndian)))
}
