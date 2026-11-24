// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_empty_utf16_variants(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("bigEndian", bytes("".data(using: .utf16BigEndian)))
    r.record("unicode", bytes("".data(using: .unicode)))
}
