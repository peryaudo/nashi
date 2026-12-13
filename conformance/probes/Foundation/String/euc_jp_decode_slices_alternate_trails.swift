// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_euc_jp_decode_slices_alternate_trails(_ r: Recorder) {
    func scalars(_ s: String?) -> [String]? { s.map { $0.unicodeScalars.map { String($0.value, radix: 16) } } }
    // Half-width kana (8E B1, 8E B2, 8E B3) between pairs whose trail is outside A1...FE:
    // A4 22, 8E 01, A0 41 and 8E 80.
    let data = Data([0x8E, 0xB1, 0xA4, 0x22, 0x8E, 0xB2, 0x8E, 0x01, 0x8E, 0xB3, 0xA0, 0x41, 0x8E, 0x80])
    // Every nonempty slice, so both bounds fall inside and between the pairs.
    for lower in 0..<data.count {
        for upper in (lower + 1)...data.count {
            r.record("\(lower)-\(upper)", scalars(String(data: data[lower..<upper], encoding: .japaneseEUC)))
        }
    }
}
