// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_mac_roman(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    for (k, s) in [("cjk", "a\u{4E2D}b"), ("emoji", "x\u{1F600}y"), ("kana", "\u{3042}"), ("euro", "\u{20AC}1")] {
        r.record(k, bytes(s.data(using: .macOSRoman, allowLossyConversion: true)))
    }
}
