// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_utf32(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("withMark", bytes("A".data(using: .utf32)))
    r.record("bigEndian", bytes("A".data(using: .utf32BigEndian)))
    r.record("littleEndian", bytes("A".data(using: .utf32LittleEndian)))
}
