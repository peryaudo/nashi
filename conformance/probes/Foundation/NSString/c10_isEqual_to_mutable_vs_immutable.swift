// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c10_isEqual_to_mutable_vs_immutable(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "abc")
    let s = ns("abc")
    r.record("isEqual", m.isEqual(to: s as String))
}
