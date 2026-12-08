// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_windows_1252(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    for (k, s) in [("czech", "\u{159}"), ("cjk", "a\u{4E2D}b"), ("undefined", "\u{81}\u{8D}\u{90}"), ("emoji", "x\u{1F600}y"), ("kana", "\u{3042}")] {
        r.record(k, bytes(s.data(using: .windowsCP1252, allowLossyConversion: true)))
    }
}
