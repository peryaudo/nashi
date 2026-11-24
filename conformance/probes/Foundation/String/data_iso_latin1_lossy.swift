// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_iso_latin1_lossy(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("bytes", bytes("\u{159}9 \u{4E2D}\u{E9}".data(using: .isoLatin1, allowLossyConversion: true)))
}
