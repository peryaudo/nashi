// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge_e_acute(_ r: Recorder) {
    let s: String = "\u{E9}"
    let x = s as NSString
    r.record("length", x.length)
}
