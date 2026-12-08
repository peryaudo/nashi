// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_isoLatin1_lossy_cyrillic_ligature(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("lossy", bytes("\u{416}x\u{FB01}\u{E7}".data(using: .isoLatin1, allowLossyConversion: true)))
    r.record("strict", bytes("\u{416}x\u{FB01}\u{E7}".data(using: .isoLatin1, allowLossyConversion: false)))
}
