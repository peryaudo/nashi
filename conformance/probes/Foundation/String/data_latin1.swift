// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_latin1(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("convertible", bytes("\u{E9}\u{FF}".data(using: .isoLatin1)))
    r.record("unconvertible", bytes("\u{20AC}".data(using: .isoLatin1)))
}
