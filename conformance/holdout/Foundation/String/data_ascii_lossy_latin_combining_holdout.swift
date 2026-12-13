// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_lossy_latin_combining_holdout(_ r: Recorder) {
    func bytes(_ s: String) -> [Int]? {
        guard let d = s.data(using: .ascii, allowLossyConversion: true) else { return nil }
        return d.map { Int($0) }
    }
    r.record("kRing", bytes("k\u{30A}"))
    r.record("nTilde", bytes("n\u{303}n"))
}
