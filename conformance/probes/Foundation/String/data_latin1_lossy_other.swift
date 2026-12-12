// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_latin1_lossy_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("bytes", bytes("\u{153}x\u{2122}\u{E9}".data(using: .isoLatin1, allowLossyConversion: true)))
    r.record("strict", bytes("\u{153}x".data(using: .isoLatin1)))
}
