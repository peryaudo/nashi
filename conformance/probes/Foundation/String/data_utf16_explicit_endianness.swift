// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_utf16_explicit_endianness(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("bigEndian", bytes("A\u{3042}".data(using: .utf16BigEndian)))
    r.record("littleEndian", bytes("A\u{3042}".data(using: .utf16LittleEndian)))
}
