// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t4_components_empty_separator(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("abc")
    r.record("receiver_length", s.length)
    r.record("pieces", s.components(separatedBy: ""))
}
