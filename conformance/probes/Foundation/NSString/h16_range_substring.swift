// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h16_range_substring(_ r: Recorder) {
    let s = "hello 😀 world"
    let sub = s[s.index(s.startIndex, offsetBy: 6)...]
    let range: Range<String.Index>? = Range(NSRange(location: 0, length: 2), in: sub)
    r.record("isNil", range == nil)
    if let range {
        r.record("text", String(sub[range]))
    }
}
