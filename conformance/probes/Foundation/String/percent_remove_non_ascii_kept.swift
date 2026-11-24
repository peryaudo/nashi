// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_non_ascii_kept(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sco("\u{E9}%20\u{1F600}".removingPercentEncoding))
}
