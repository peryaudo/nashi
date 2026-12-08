// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_euc_jp_code_set_3(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("code_set_3", sco(String(data: Data([0x8F, 0xAB, 0xB1]), encoding: .japaneseEUC)))
    r.record("code_set_1", sco(String(data: Data([0xA4, 0xA2]), encoding: .japaneseEUC)))
    r.record("code_set_2", sco(String(data: Data([0x8E, 0xB1]), encoding: .japaneseEUC)))
}
