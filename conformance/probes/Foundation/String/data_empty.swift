// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_empty(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("utf8", bytes("".data(using: .utf8)))
    r.record("utf16", bytes("".data(using: .utf16)))
    r.record("utf32", bytes("".data(using: .utf32)))
    r.record("ascii", bytes("".data(using: .ascii)))
}
