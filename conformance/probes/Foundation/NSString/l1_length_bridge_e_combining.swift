// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge_e_combining(_ r: Recorder) {
    let s: String = "e\u{301}"
    let x = s as NSString
    r.record("length", x.length)
}
