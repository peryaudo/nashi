// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_utf32_big_endian_non_bmp_variant(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("big", bytes("a\u{10000}".data(using: .utf32BigEndian)))
    r.record("little", bytes("\u{1F680}".data(using: .utf32LittleEndian)))
    r.record("utf16Big", bytes("\u{1F680}".data(using: .utf16BigEndian)))
    r.record("bomUtf16", bytes("ab".data(using: .utf16)))
}
