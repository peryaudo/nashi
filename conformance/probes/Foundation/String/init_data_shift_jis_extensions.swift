// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_shift_jis_extensions(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("nec_row13", sco(String(data: Data([0x87, 0x40, 0x87, 0x54]), encoding: .shiftJIS)))
    r.record("ibm_ext", sco(String(data: Data([0xFA, 0x40, 0xED, 0x40]), encoding: .shiftJIS)))
    r.record("user_defined", sco(String(data: Data([0xF0, 0x40]), encoding: .shiftJIS)))
    r.record("yen_overline", sco(String(data: Data([0x5C, 0x7E, 0x7F]), encoding: .shiftJIS)))
}
