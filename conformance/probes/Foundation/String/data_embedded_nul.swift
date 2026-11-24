// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_embedded_nul(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("bytes", bytes("a\u{0}b".data(using: .utf8)))
}
