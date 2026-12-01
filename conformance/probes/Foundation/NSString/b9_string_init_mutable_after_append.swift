// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b9_string_init_mutable_after_append(_ r: Recorder) {
    let m = NSMutableString(string: "abc")
    let s = String(m)
    m.append("d")
    r.record("value", s)
}
