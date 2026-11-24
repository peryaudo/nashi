// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_utf16_mark_only(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", String(data: Data([0xFF, 0xFE]), encoding: .utf16))
    r.record("utf8MarkOnly", sco(String(data: Data([0xEF, 0xBB, 0xBF]), encoding: .utf8)))
}
