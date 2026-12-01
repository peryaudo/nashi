// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge_nul(_ r: Recorder) {
    let s: String = "a\u{0}b"
    let x = s as NSString
    r.record("length", x.length)
}
