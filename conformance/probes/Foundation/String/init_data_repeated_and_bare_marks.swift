// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_repeated_and_bare_marks(_ r: Recorder) {
    func sc(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    func sco(_ s: String?) -> [String]? { guard let s else { return nil }; return sc(s) }
    r.record("utf8MarkThenNul", sco(String(data: Data([0xEF, 0xBB, 0xBF, 0x00]), encoding: .utf8)))
    r.record("utf8TwoMarks", sco(String(data: Data([0xEF, 0xBB, 0xBF, 0xEF, 0xBB, 0xBF]), encoding: .utf8)))
    r.record("utf32BigMarkOnly", sco(String(data: Data([0x00, 0x00, 0xFE, 0xFF]), encoding: .utf32)))
}
