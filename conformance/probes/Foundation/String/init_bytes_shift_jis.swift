// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_shift_jis(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("kana", sco(String(bytes: [UInt8]([0x82, 0xA0, 0x83, 0x41]), encoding: .shiftJIS)))
    r.record("halfwidth", sco(String(bytes: [UInt8]([0xB1, 0xDF]), encoding: .shiftJIS)))
    r.record("backslash", sco(String(bytes: [UInt8]([0x5C, 0x7E]), encoding: .shiftJIS)))
    r.record("wave", sco(String(bytes: [UInt8]([0x81, 0x60]), encoding: .shiftJIS)))
    r.record("truncated", sco(String(bytes: [UInt8]([0x82]), encoding: .shiftJIS)))
}
