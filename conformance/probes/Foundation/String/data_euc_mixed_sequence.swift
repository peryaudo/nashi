// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_euc_mixed_sequence(_ r: Recorder) {
    func scalars(_ s: String?) -> [Int]? { s.map { $0.unicodeScalars.map { Int($0.value) } } }
    let base: [UInt8] = [0x41, 0xA0, 0x42, 0xA4, 0x22, 0x8E, 0x01, 0x43]
    r.record("full", scalars(String(data: Data(base), encoding: .japaneseEUC)))
    r.record("trailing8E", scalars(String(data: Data(base + [0x8E]), encoding: .japaneseEUC)))
    r.record("prefix", scalars(String(data: Data(Array(base[0..<5])), encoding: .japaneseEUC)))
}
