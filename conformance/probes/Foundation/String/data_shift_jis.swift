// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_shift_jis(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("kana", bytes("\u{3042}A".data(using: .shiftJIS)))
    r.record("unconvertible", bytes("\u{E9}".data(using: .shiftJIS)))
}
