// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_latin1_lossy_base_only(_ r: Recorder) {
    func bytes(_ s: String) -> [Int]? {
        guard let d = s.data(using: .isoLatin1, allowLossyConversion: true) else { return nil }
        return d.map { Int($0) }
    }
    r.record("q", bytes("q"))
    r.record("ez", bytes("ez"))
}
