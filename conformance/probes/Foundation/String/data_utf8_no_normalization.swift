// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_utf8_no_normalization(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("decomposed", bytes("e\u{301}".data(using: .utf8)))
    r.record("precomposed", bytes("\u{E9}".data(using: .utf8)))
}
