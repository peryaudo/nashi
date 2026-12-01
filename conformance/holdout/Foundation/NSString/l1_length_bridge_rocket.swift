// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge_rocket(_ r: Recorder) {
    let s: String = "\u{1F680}"
    let x = s as NSString
    r.record("length", x.length)
}
