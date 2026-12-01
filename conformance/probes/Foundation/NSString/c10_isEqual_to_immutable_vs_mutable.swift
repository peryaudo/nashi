// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c10_isEqual_to_immutable_vs_mutable(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "abc")
    let s = ns("abc")
    r.record("isEqual", s.isEqual(to: m as String))
}
