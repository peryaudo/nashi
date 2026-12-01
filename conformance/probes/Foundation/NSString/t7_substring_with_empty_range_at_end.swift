// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t7_substring_with_empty_range_at_end(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("hello")
    r.record("length", s.length)
    r.record("result", s.substring(with: NSRange(location: 5, length: 0)))
}
