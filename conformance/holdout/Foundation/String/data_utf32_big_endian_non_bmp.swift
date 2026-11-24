// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_utf32_big_endian_non_bmp(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("bytes", bytes("\u{1F600}".data(using: .utf32BigEndian)))
}
