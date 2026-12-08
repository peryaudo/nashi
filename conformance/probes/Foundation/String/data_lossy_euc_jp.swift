// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_euc_jp(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    for (k, s) in [("latin", "a\u{E9}b"), ("euro", "\u{20AC}"), ("czech", "\u{159}"), ("emoji", "x\u{1F600}y"), ("mixed", "\u{3042}\u{E9}\u{30A2}")] {
        r.record(k, bytes(s.data(using: .japaneseEUC, allowLossyConversion: true)))
    }
}
