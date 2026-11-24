// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf8(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let data = Data([0x61, 0xC3, 0xA9, 0xE2, 0x82, 0xAC])
    r.record("scalars", sco(String(data: data, encoding: .utf8)))
}
