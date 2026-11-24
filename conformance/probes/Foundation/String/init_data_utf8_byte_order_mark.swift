// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf8_byte_order_mark(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("scalars", sco(String(data: Data([0xEF, 0xBB, 0xBF, 0x41]), encoding: .utf8)))
}
