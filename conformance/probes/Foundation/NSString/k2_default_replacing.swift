// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k2_default_replacing(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("banana")
    let part = NSRange(location: 1, length: 4)
    r.record("default", s.replacingOccurrences(of: "a", with: "o", range: part))
    r.record("empty_options", s.replacingOccurrences(of: "a", with: "o", options: [], range: part))
}
