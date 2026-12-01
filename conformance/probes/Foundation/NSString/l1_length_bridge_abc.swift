// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge_abc(_ r: Recorder) {
    let s: String = "abc"
    let x = s as NSString
    r.record("length", x.length)
}
