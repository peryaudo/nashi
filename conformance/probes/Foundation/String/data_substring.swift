// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_substring(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    let slice = "skip\u{E9}!".dropFirst(4)
    r.record("bytes", bytes(slice.data(using: .utf8)))
}
