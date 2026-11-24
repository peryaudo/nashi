// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf16_byte_order_mark(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("littleEndianMark", sco(String(data: Data([0xFF, 0xFE, 0x41, 0x00]), encoding: .utf16)))
    r.record("bigEndianMark", sco(String(data: Data([0xFE, 0xFF, 0x00, 0x41]), encoding: .utf16)))
}
